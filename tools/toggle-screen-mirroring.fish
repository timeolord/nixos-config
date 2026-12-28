# show the focused screen on every other screen, run it again to go back to separate screens
# a reload brings the screens back but leaves every workspace on the mirrored one, so their places are saved as lua first
set workspace_restore_script $XDG_RUNTIME_DIR/restore-workspaces-after-mirroring.lua

if hyprctl monitors all -j | jq -e 'any(.mirrorOf != "none")' >/dev/null
    hyprctl reload
    and hyprctl eval (cat $workspace_restore_script | string collect)
else
    # the workspace each screen shows goes last, so it ends up on top. only numbered workspaces are handled
    begin
        hyprctl workspaces -j | jq 'map({id, monitor})'
        hyprctl monitors -j | jq 'map({id: .activeWorkspace.id, monitor: .name})'
    end | jq -rs 'add[] | select(.id > 0) | "do local monitor = hl.get_monitor(\(.monitor | tojson)); if monitor then monitor:set_workspace(\(.id)) end end"' >$workspace_restore_script
    and hyprctl eval '
        -- no screen is focused right after the mirrored one is unplugged, so fall back to the first
        local mirrored_monitor = hl.get_active_monitor() or hl.get_monitors()[1]
        for _, monitor in ipairs(hl.get_monitors()) do
            if monitor ~= mirrored_monitor then hl.monitor({ output = monitor.name, mirror = mirrored_monitor.name }) end
        end'
end
