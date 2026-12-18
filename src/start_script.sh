#!/usr/bin/env bash
# Image entrypoint for comfyui-h3-combat-lab

TEMPLATE_DIR=/comfyui-h3-combat-lab
TEMPLATE_URL=https://github.com/son8902003/comfyui-h3-combat-lab.git
TEMPLATE_BRANCH=main
RUNTIME_DIR=/comfyui-runtime
RUNTIME_URL=https://github.com/Hearmeman24/comfyui-runtime.git

sync_template() {
    if [ -d "$TEMPLATE_DIR/.git" ]; then
        git -C "$TEMPLATE_DIR" fetch --depth=1 origin "$TEMPLATE_BRANCH" &&
        git -C "$TEMPLATE_DIR" reset --hard "origin/$TEMPLATE_BRANCH"
    else
        rm -rf "$TEMPLATE_DIR" &&
        git clone --depth=1 --branch "$TEMPLATE_BRANCH" "$TEMPLATE_URL" "$TEMPLATE_DIR"
    fi
}

ok=""
for attempt in 1 2 3 4 5; do
    if sync_template; then ok=1; break; fi
    echo "⚠️  template repo sync attempt $attempt failed. Retrying in $((attempt * 5))s..."
    sleep $((attempt * 5))
done

if [ -z "$ok" ]; then
    if [ -d "$TEMPLATE_DIR/.git" ]; then
        echo "⚠️  GitHub unreachable. Booting with existing on-disk template copy."
    else
        echo "❌ Could not clone $TEMPLATE_URL and no local copy exists. Aborting." >&2
        exit 1
    fi
fi

RUNTIME_REF="$(python3 -c "import json, sys; print(json.load(open(sys.argv[1]))['runtime_ref'])" "$TEMPLATE_DIR/pins.json" 2>/dev/null)"
if [ -z "$RUNTIME_REF" ]; then
    RUNTIME_REF=main
fi

sync_runtime() {
    if [ ! -d "$RUNTIME_DIR/.git" ]; then
        rm -rf "$RUNTIME_DIR"
        git clone "$RUNTIME_URL" "$RUNTIME_DIR" || return 1
    fi
    git -C "$RUNTIME_DIR" fetch origin "$RUNTIME_REF" &&
    git -C "$RUNTIME_DIR" reset --hard FETCH_HEAD
}

ok=""
for attempt in 1 2 3 4 5; do
    if sync_runtime; then ok=1; break; fi
    echo "⚠️  runtime repo sync attempt $attempt failed. Retrying in $((attempt * 5))s..."
    sleep $((attempt * 5))
done

if [ -z "$ok" ] && [ ! -d "$RUNTIME_DIR/.git" ]; then
    echo "❌ Could not clone $RUNTIME_URL and no local copy exists. Aborting." >&2
    exit 1
fi

exec bash /comfyui-runtime/src/start.sh "$TEMPLATE_DIR"
