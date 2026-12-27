function omp --wraps omp --description 'omp mit Repo-GH_TOKEN, in Herdr innerhalb von fence'
    # HERDR_ENV ist in jedem Herdr-Pane gesetzt, auch beim Wiederherstellen einer Sitzung.
    if set -q HERDR_ENV
        fomp $argv
    else
        set --local token (github_agent_token)
        set --local token_env
        test -n "$token"; and set token_env "GH_TOKEN=$token"
        env $token_env omp $argv
    end
end
