function fomp --wraps omp --description 'omp in fence, with the repo GH_TOKEN'
    set --local gh_token (github_agent_token)
    set --local gh_token_env
    test -n "$gh_token"; and set gh_token_env "GH_TOKEN=$gh_token"

    # stderr, so the output of `omp -p` stays clean.
    echo 'fomp: starting omp in fence' >&2
    # env runs the omp binary, not the omp function: no recursion.
    env HERDR_AGENT=omp $gh_token_env fence -- omp $argv
end
