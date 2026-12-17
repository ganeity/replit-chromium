# Chromium browser preview

## Run

The Nix configuration provides Chromium and Xpra. Start the project with:

```sh
bash run.sh
```

Forward port `14500` in your editor and open it in a browser. Xpra serves its
HTML5 client on that port and displays the Chromium window there. Xpra listens
on all interfaces so the editor's port-forwarding proxy can reach it. Keep the
forwarded port private; the Xpra server does not configure authentication.

Set `PORT` to use a different local port. Set `CHROMIUM_PROFILE_DIR` to change
where Chromium stores its profile.