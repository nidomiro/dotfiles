function fomp --wraps omp --description 'omp in fence, mit Repo-GH_TOKEN'
    set --local gh_token (github_agent_token)
    set --local gh_token_env
    test -n "$gh_token"; and set gh_token_env "GH_TOKEN=$gh_token"

    # env startet das omp-Binary, nicht die Funktion omp: keine Rekursion.
    env HERDR_AGENT=omp $token_env fence -- omp $argv
end
