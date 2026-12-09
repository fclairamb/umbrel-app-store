# fclairamb/umbrel-app-store

Umbrel community app store that carries SolidPing. Created on 2026-12-09, after Umbrel paused new app
submissions and closed [getumbrel/umbrel-apps#6139](https://github.com/getumbrel/umbrel-apps/pull/6139).
The app request that asks Umbrel to package it in the official store is
[getumbrel/umbrel-apps#6519](https://github.com/getumbrel/umbrel-apps/issues/6519).

## Layout

- `umbrel-app-store.yml`: store id `fclairamb`. Every app id starts with `fclairamb-`.
- `fclairamb-solidping/`: `umbrel-app.yml` (manifest) and `docker-compose.yml`.
- `scripts/check.sh`: run by CI. Ids, manifest version against the image tag, image present for amd64 and arm64.
- Renovate bumps the image tag and digest, the manifest `version` and the README table, and merges on green.

Packaging rules: the `umbrel-package-app` and `umbrel-test-app` skills in `.agents/skills/` of
`getumbrel/umbrel-apps` (see their "Community App Stores" section).

## Choices to keep

- `SP_ADMIN_PASSWORD: ${APP_PASSWORD}` with `deterministicPassword: true`: Umbrel shows the first login.
  SolidPing generates a random admin password otherwise, which an Umbrel user could only find in the logs.
- `PROXY_AUTH_ADD: "false"`: status pages, heartbeat URLs, the API and private agents must work without an Umbrel session.
- No `cap_add`: ICMP checks work with Docker's default capabilities on umbrelOS.
- `icon` and `gallery` point to `deploy/casaos/solidping/` of the SolidPing repo at a release tag. Renovate does not move them.

## Testing on umbrelOS

Umbrel adds a store by its GitHub URL (default branch), so a change is tested once it is on `main`,
or by copying the app folder into the store's clone inside the test machine
(`/home/umbrel/umbrel/app-stores/fclairamb-umbrel-app-store-github-*/`).

```bash
docker run -d --name umbrelos-test --privileged --network host --volume umbrelos-test:/data \
  ghcr.io/getumbrel/umbrelos:2.0.2 /sbin/init          # OrbStack; image is about 5 GB
docker exec -it umbrelos-test bash
umbreld client user.register.mutate --name tester --password '<throwaway>'
umbreld client appStore.addRepository.mutate --url https://github.com/fclairamb/umbrel-app-store
umbreld client apps.install.mutate --appId fclairamb-solidping
umbreld client apps.state.query --appId fclairamb-solidping      # wait for "ready"
umbreld client apps.list.query                                   # defaultUsername, defaultPassword
umbreld client apps.restart.mutate --appId fclairamb-solidping
curl -s http://localhost:4747/api/mgmt/version                   # through Umbrel's app port, also over https
docker rm -f umbrelos-test && docker volume rm umbrelos-test
```

- `umbreld client appStore.registry.query` truncates its output: a community store's apps do not show in it.
  Install the app and read `apps.list.query` instead.
- Check a release with: login as `admin@solidping.io` with Umbrel's password, forced password change,
  create a check, restart through Umbrel, login again, checks still there and `up`, no error in `docker logs`.
- 0.66.0 passed this on umbrelOS 2.0.2 (arm64) on 2026-12-09. The Umbrel web UI itself (store page, icon,
  gallery, credentials dialog) was not opened in a browser.
