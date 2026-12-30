function github_agent_token --description 'Print the GitHub agent token for the origin repo'
    set --local repo (git remote get-url origin 2>/dev/null \
        | string replace --filter --regex '^.*github\.com[:/](.+?)(\.git)?$' '$1')
    test -n "$repo"; or return 1

    if command -q secret-tool
        # Linux: secret-tool store --label="GitHub Agent $repo" service github-agent repo <owner/repo>
        secret-tool lookup service github-agent repo $repo
    else if command -q security
        # macOS: security add-generic-password -s github-agent -a <owner/repo> -w
        security find-generic-password -s github-agent -a $repo -w 2>/dev/null
    else
        return 1
    end
end
