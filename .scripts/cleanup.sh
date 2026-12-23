#!/bin/sh
#
# Shared lifecycle helpers for Unikraft catalog-core run and test scripts.
#
# Ensures each script only stops the guest process group it started and only
# removes network interfaces it created, instead of tearing down unrelated VMs
# or host bridges such as libvirt's virbr0.

UK_BRIDGE="${UK_BRIDGE:-ukbr0}"
UK_TAP="${UK_TAP:-uktap0}"

uk_record_iface()
{
    iface="$1"
    if test -n "${UK_IFACE_STATE_FILE:-}"; then
        printf '%s\n' "$iface" >> "$UK_IFACE_STATE_FILE"
    else
        case " ${UK_CREATED_IFACES:-} " in
            *" $iface "*) ;;
            *) UK_CREATED_IFACES="${UK_CREATED_IFACES:+$UK_CREATED_IFACES }$iface" ;;
        esac
    fi
}

uk_iface_exists()
{
    ip link show dev "$1" > /dev/null 2>&1
}

uk_setup_bridge()
{
    iface="$1"
    cidr="$2"

    if uk_iface_exists "$iface"; then
        echo "Error: bridge interface '$iface' already exists; refusing to delete or overwrite it." 1>&2
        echo "Set UK_BRIDGE to an unused interface name or remove '$iface' manually." 1>&2
        return 1
    fi

    sudo ip link add dev "$iface" type bridge || return 1
    if ! sudo ip address add "$cidr" dev "$iface" || ! sudo ip link set dev "$iface" up; then
        sudo ip link set dev "$iface" down > /dev/null 2>&1
        sudo ip link del dev "$iface" > /dev/null 2>&1
        return 1
    fi
    uk_record_iface "$iface"
}

uk_setup_tap()
{
    iface="$1"
    cidr="$2"

    if uk_iface_exists "$iface"; then
        echo "Error: tap interface '$iface' already exists; refusing to delete or overwrite it." 1>&2
        echo "Set UK_TAP to an unused interface name or remove '$iface' manually." 1>&2
        return 1
    fi

    sudo ip tuntap add dev "$iface" mode tap || return 1
    if ! sudo ip address add "$cidr" dev "$iface" || ! sudo ip link set dev "$iface" up; then
        sudo ip link set dev "$iface" down > /dev/null 2>&1
        sudo ip link del dev "$iface" > /dev/null 2>&1
        return 1
    fi
    uk_record_iface "$iface"
}

uk_teardown_created_ifaces()
{
    if test -n "${UK_IFACE_STATE_FILE:-}" && test -f "$UK_IFACE_STATE_FILE"; then
        while IFS= read -r iface; do
            if test -n "$iface"; then
                sudo ip link set dev "$iface" down > /dev/null 2>&1
                sudo ip link del dev "$iface" > /dev/null 2>&1
            fi
        done < "$UK_IFACE_STATE_FILE"
        rm -f -- "$UK_IFACE_STATE_FILE"
    fi

    if test -n "${UK_CREATED_IFACES:-}"; then
        for iface in $UK_CREATED_IFACES; do
            sudo ip link set dev "$iface" down > /dev/null 2>&1
            sudo ip link del dev "$iface" > /dev/null 2>&1
        done
        UK_CREATED_IFACES=""
    fi
}

uk_stop_process_group()
{
    pgid="$1"
    if test -z "$pgid"; then
        return 0
    fi

    # Skip signalling if the process group is already gone.
    # Avoid plain `kill --` because dash and BusyBox sh reject `--` here.
    if ! kill -0 "-$pgid" > /dev/null 2>&1 &&
        ! sudo -n kill -0 -- "-$pgid" > /dev/null 2>&1; then
        return 0
    fi

    # Signal both as the current user and via sudo so root children in a mixed
    # process group (e.g. a shell wrapper launching `sudo qemu-system-*`) receive
    # the signal even if another process in the group is already owned by us.
    kill -TERM "-$pgid" > /dev/null 2>&1
    sudo -n kill -TERM -- "-$pgid" > /dev/null 2>&1

    # Give the guest a brief chance to exit cleanly before SIGKILL.
    tries=0
    while test "$tries" -lt 20; do
        if ! kill -0 "-$pgid" > /dev/null 2>&1 &&
            ! sudo -n kill -0 -- "-$pgid" > /dev/null 2>&1; then
            return 0
        fi
        sleep 0.1
        tries=$((tries + 1))
    done

    kill -KILL "-$pgid" > /dev/null 2>&1
    sudo -n kill -KILL -- "-$pgid" > /dev/null 2>&1
}

uk_clean_up()
{
    if test -n "${UK_INSTANCE_PID:-}"; then
        uk_stop_process_group "$UK_INSTANCE_PID"
        wait "$UK_INSTANCE_PID" > /dev/null 2>&1
        UK_INSTANCE_PID=""
    fi
    uk_teardown_created_ifaces
    if test -n "${UK_IFACE_STATE_FILE:-}"; then
        rm -f -- "$UK_IFACE_STATE_FILE"
        UK_IFACE_STATE_FILE=""
    fi
}
