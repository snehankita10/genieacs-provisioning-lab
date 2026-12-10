# genieacs-provisioning-lab
Hands-on TR-069 (CWMP) lab: GenieACS in Docker with JavaScript provisioning scripts for a simulated CPE
# GenieACS Provisioning Lab

A hands-on lab for learning TR-069 (CWMP) device management. It runs
[GenieACS](https://genieacs.com/), an open-source Auto Configuration Server (ACS),
in Docker with a simulated CPE, and uses JavaScript provisioning scripts to
configure the device.

**Status:** In progress

## Why this project

I have 8+ years of telecom software experience, including ACS customisation and
JavaScript device-operation scripts. This lab is where I'm building a public,
hands-on project with an open-source ACS, and extending into the TR-181 data
model and TR-369 (USP).

## What it covers

- [x] Run GenieACS (CWMP, NBI, file server, UI) with Docker Compose
- [ ] Connect a simulated CPE and observe the Inform session
- [ ] Capture the TR-069 session in Wireshark and map each message to the flow
- [ ] Provision on first boot (`0 BOOTSTRAP`) using a JavaScript provision
- [ ] Change a parameter (for example a Wi-Fi SSID) using TR-181 paths
- [ ] Firmware-upgrade preset
- [ ] Query devices through the northbound REST API (NBI)

## Architecture

| Service | Port | Role |
|---|---|---|
| `cwmp` | 7547 | Where CPEs connect (the TR-069 endpoint) |
| `nbi` | 7557 | Northbound REST API |
| `fs` | 7567 | Serves firmware and config files |
| `ui` | 3000 | Web console |
| `mongo` | internal | Database |

## Getting started

Requirements: Docker and Docker Compose.

```bash
git clone https://github.com/snehankita10/genieacs-provisioning-lab.git
cd genieacs-provisioning-lab
docker compose up -d --build
```

Open http://localhost:3000 and change the default admin password on first login.

> This lab is for local learning only. Don't expose these ports to the internet.

## What I'm learning

Notes will go in `/notes`: the TR-069 session flow, TR-181 vs TR-098, and
the move from TR-069 to USP (TR-369).

## License

MIT
