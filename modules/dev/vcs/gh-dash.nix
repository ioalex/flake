{
  den.aspects.dev.gh-dash.homeManager = {
    programs.gh-dash = {
      enable = true;
      settings = {
        prSections = [
          {
            title = "pull requests";
            filters = "is:open author:@me";
          }
          {
            title = "review";
            filters = "is:open review-requested:@me";
          }
          {
            title = "involved";
            filters = "is:open involves:@me -author:@me";
          }
        ];
        issuesSections = [
          {
            title = "issues";
            filters = "is:open author:@me";
          }
          {
            title = "assigned";
            filters = "is:open assignee:@me";
          }
          {
            title = "involved";
            filters = "is:open involves:@me -author:@me";
          }
        ];
      };
    };
  };
}
