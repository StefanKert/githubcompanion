# GitHub Integration

## Authentication
- Uses GitHub CLI (`gh`) auth for API access.
- Errors prompt the user to run `gh auth login`.

## Data Source
- Pulls notifications from `gh api notifications --paginate`.
- Maps reasons into attention kinds (review requested, mentions, failing checks, and other).

## Screenshots
![GitHub notifications in dashboard](screenshots/github-dashboard.png)
