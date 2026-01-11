#!/system/bin/sh
# Auto Touch IDC generator – Magisk service
# Runs at every boot

TARGET_DIR="/data/system/devices/idc"
TEMPLATE="/system/etc/idc/auto-touch.idc.template"

mkdir -p "$TARGET_DIR"

getevent -lp | while read -r line; do
    case "$line" in
        *'name:"'*)
            DEV_NAME=$(echo "$line" | sed -n 's/.*name:"\(.*\)".*/\1/p')
            IS_TOUCH=0
            ;;
        *'ABS_MT_POSITION_X'*|*'ABS_X'*)
            IS_TOUCH=1
            ;;
        *)
            continue
            ;;
    esac

    if [ "$IS_TOUCH" = "1" ] && [ -n "$DEV_NAME" ]; then
        SAFE_NAME=$(echo "$DEV_NAME" | sed 's/[^A-Za-z0-9._-]/_/g')
        OUT="$TARGET_DIR/$SAFE_NAME.idc"

        sed "s/{{DEVICE_NAME}}/$DEV_NAME/g" "$TEMPLATE" > "$OUT"
        chmod 644 "$OUT"
        chown system:system "$OUT"

        IS_TOUCH=0
        DEV_NAME=""
    fi
done