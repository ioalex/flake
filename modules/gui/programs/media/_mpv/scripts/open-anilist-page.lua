function callback(success, result, error)
    if result.status == 0 then
        mp.osd_message("Launched browser", 1)
    else
        mp.osd_message("Unable to find Anilist URL.", 3)
    end
end

function launch_anilist()
    mp.osd_message("Finding Anilist URL...", 30)
    local table = {}
    table.name = "subprocess"
    -- Nix-wrapped helper (requests + guessit) is on PATH via programs.mpv.extraMakeWrapperArgs
    table.args = {"open-anilist-page", mp.get_property("filename")}
    local cmd = mp.command_native_async(table, callback)
end

-- change key binding as desired
mp.add_key_binding('ctrl+a', 'launch_anilist', launch_anilist)
