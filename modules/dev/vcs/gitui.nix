{
  den.aspects.dev.gitui.homeManager = {
    programs.gitui = {
      enable = true;
      keyConfig = ''
        (
            open_help: Some(( code: F(1), modifiers: "")),
            move_left: Some(( code: Char('h'), modifiers: "")),
            move_right: Some(( code: Char('l'), modifiers: "")),
            move_up: Some(( code: Char('k'), modifiers: "")),
            move_down: Some(( code: Char('j'), modifiers: "")),
            popup_up: Some(( code: Char('p'), modifiers: "CONTROL")),
            popup_down: Some(( code: Char('n'), modifiers: "CONTROL")),
            page_up: Some(( code: Char('b'), modifiers: "CONTROL")),
            page_down: Some(( code: Char('f'), modifiers: "CONTROL")),
            home: Some(( code: Char('g'), modifiers: "")),
            end: Some(( code: Char('G'), modifiers: "SHIFT")),
            shift_up: Some(( code: Char('K'), modifiers: "SHIFT")),
            shift_down: Some(( code: Char('J'), modifiers: "SHIFT")),
            edit_file: Some(( code: Char('I'), modifiers: "SHIFT")),
            status_reset_item: Some(( code: Char('U'), modifiers: "SHIFT")),
            diff_reset_lines: Some(( code: Char('u'), modifiers: "")),
            diff_stage_lines: Some(( code: Char('s'), modifiers: "")),
            stashing_save: Some(( code: Char('w'), modifiers: "")),
            stashing_toggle_index: Some(( code: Char('m'), modifiers: "")),
            stash_open: Some(( code: Char('l'), modifiers: "")),
            abort_merge: Some(( code: Char('M'), modifiers: "SHIFT")),
        )
      '';
      theme = ''
        (
            selected_tab: None,
            command_fg: Some(Rgb(235, 219, 178)),
            selection_bg: Some(Rgb(80, 73, 69)),
            selection_fg: Some(Rgb(235, 219, 178)),
            cmdbar_bg: Some(Rgb(40, 40, 40)),
            cmdbar_extra_lines_bg: Some(Rgb(40, 40, 40)),
            disabled_fg: Some(Rgb(124, 111, 100)),
            diff_line_add: Some(Rgb(184, 187, 38)),
            diff_line_delete: Some(Rgb(251, 73, 52)),
            diff_file_added: Some(Rgb(250, 189, 47)),
            diff_file_removed: Some(Rgb(251, 73, 52)),
            diff_file_moved: Some(Rgb(211, 134, 155)),
            diff_file_modified: Some(Rgb(254, 128, 25)),
            commit_hash: Some(Rgb(131, 165, 152)),
            commit_time: Some(Rgb(189, 174, 147)),
            commit_author: Some(Rgb(142, 192, 124)),
            danger_fg: Some(Rgb(251, 73, 52)),
            push_gauge_bg: Some(Rgb(131, 165, 152)),
            push_gauge_fg: Some(Rgb(40, 40, 40)),
            tag_fg: Some(Rgb(250, 189, 47)),
            branch_fg: Some(Rgb(142, 192, 124)),
        )
      '';
    };
  };
}
