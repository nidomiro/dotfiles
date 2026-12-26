function bwu --description 'Log in to or unlock Bitwarden and export BW_SESSION'
    set -l session
    if bw login --check >/dev/null 2>&1
        set session (bw unlock --raw)
        or return
    else
        # the server can only be changed while logged out
        bw config server https://vault.bitwarden.eu
        or return
        set session (bw login --raw)
        or return
    end
    set -gx BW_SESSION $session
end
