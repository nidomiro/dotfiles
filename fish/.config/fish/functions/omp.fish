function omp --wraps omp --description 'omp with the repo GH_TOKEN, in fence inside Herdr'
    # HERDR_ENV is set in every Herdr pane, including while restoring a session.
    if set -q HERDR_ENV
        fomp $argv
    else
        set --local token (github_agent_token)
        set --local token_env
        test -n "$token"; and set token_env "GH_TOKEN=$token"
        env $token_env omp $argv
    end
end
