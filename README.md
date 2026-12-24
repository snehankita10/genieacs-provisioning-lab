# GenieACS Provisioning Lab

A hands-on TR-069 (CWMP) device-management lab using [GenieACS](https://genieacs.com/), Docker Compose, MongoDB, and a simulated customer-premises equipment (CPE) device. The project is being developed incrementally to demonstrate ACS deployment, device onboarding, data-model exploration, and JavaScript-based provisioning.

**Status:** In progress. GenieACS is running in Docker Compose, and one simulated Huawei BM632w CPE has successfully registered with the ACS. Provisioning workflows, packet capture, and TR-181 exercises are planned.

## Why this project

I have 8+ years of telecom software experience, including ACS customisation and JavaScript device-operation scripts. This lab is a public, practical project using an open-source ACS to demonstrate and extend that experience through repeatable device-management exercises.

## What it covers

- [x] Deploy GenieACS (CWMP, NBI, file server, UI) and MongoDB with Docker Compose.
- [x] Start a TR-069 client simulator and register a simulated Huawei BM632w CPE.
- [x] Observe the registered device and its Inform status in the GenieACS UI.
- [x] Inspect the supplied TR-098-style device data-model CSV.
- [ ] Capture a TR-069 session in Wireshark and map messages to the CWMP flow.
- [ ] Build and test a JavaScript provisioning script for a first-boot (`0 BOOTSTRAP`) workflow.
- [ ] Read and change selected device parameters through GenieACS.
- [ ] Create and test a provisioning preset.
- [ ] Demonstrate a firmware-download/upgrade workflow using a safe test file and suitable simulator support.
- [ ] Query devices through the northbound REST API (NBI).
- [ ] Create or adapt a TR-181 Device:2 simulator profile and compare it with the TR-098-style profile.
- [ ] Document repeatable test cases, results, and troubleshooting.

## Architecture

The current lab runs in an Ubuntu Server virtual machine hosted by Oracle VirtualBox on a Windows computer. GenieACS and MongoDB run in Docker containers. The CPE simulator currently runs directly on the Ubuntu VM, outside Docker.

| Service | Port | Role |
|---|---:|---|
| `cwmp` | 7547 | TR-069/CWMP endpoint used by CPEs |
| `nbi` | 7557 | Northbound API for external applications |
| `fs` | 7567 | GenieACS file server |
| `ui` | 3000 | Web interface |
| `mongo` | 27017 (internal) | Database used by GenieACS |

MongoDB uses a persistent Docker volume. Its port is not published to the VM host in the current Compose configuration.

### Network paths

The Windows browser reaches the GenieACS UI through VirtualBox NAT port forwarding:

`Windows browser (127.0.0.1:3000) -> VirtualBox forwarded port -> Ubuntu VM:3000 -> Docker-published UI port -> UI container`

The simulator runs directly on Ubuntu and contacts the CWMP service through the port published by Docker:

`genieacs-sim -> http://127.0.0.1:7547/ -> Ubuntu VM published port -> CWMP container`

If the simulator is later run inside the same Docker Compose network, it can use the Compose service name, for example `http://cwmp:7547/`. If GenieACS were installed directly on Ubuntu rather than in Docker, a simulator running on that same VM could also use `http://127.0.0.1:7547/`.

## Getting started

Requirements:

- Ubuntu Server VM or Linux host.
- Docker Engine and Docker Compose plugin.
- Node.js and npm to run the simulator.
- A web browser to access the GenieACS UI.

Build the GenieACS image and start the Compose services from the directory containing the `Dockerfile` and `docker-compose.yml`:

```bash
sudo docker build -t genieacs-lab:1.2.16 .
sudo docker compose up -d
sudo docker compose ps
```

Open the UI at `http://localhost:3000` from the Ubuntu host, or use the configured VirtualBox port-forwarding address from the Windows host.

The deployment uses a local `.env` file for the GenieACS UI JWT secret. Create your own local secret; **never commit `.env` or publish its contents**. A sanitized `.env.example` with placeholder values may be committed instead.

## Simulator

The lab currently uses [`genieacs-sim`](https://github.com/zaidka/genieacs-sim), maintained as a separate clone rather than copied into this repository.

The simulator's `package.json` declares Node.js `>=6.9.2 <7.0`. In the current lab environment, `npm install` completed under Node.js `v22.22.1` and npm `9.2.0`, but emitted an `EBADENGINE` warning. This is an older simulator, so compatibility with other Node.js versions should not be assumed without testing.

From the simulator directory, the initial CPE was started with:

```bash
./genieacs-sim --acs-url http://127.0.0.1:7547/
```

Useful command-line options include:

| Option | Purpose | Default |
|---|---|---|
| `-u`, `--acs-url` | ACS URL | `http://127.0.0.1:7547/` |
| `-m`, `--data-model` | Data-model file | Supplied Huawei CSV |
| `-p`, `--processes` | Number of simulated devices | `1` |
| `-w`, `--wait` | Delay between worker starts (ms) | `1000` |
| `-s`, `--serial` | Serial-number offset | `0` |

## First successful CPE registration

**Completed:** One simulated device successfully contacted GenieACS over CWMP and appeared in the GenieACS UI.

Observed details:

- Device ID shown in GenieACS: `202BC1-BM632w-000000`
- Manufacturer: Huawei Technologies Co., Ltd.
- OUI: `202BC1`
- Product class: `BM632w`
- Hardware version displayed: `40501`
- Software version displayed: `V100R001IRQC56B017`
- UI status: `Online now`
- An Inform timestamp was displayed on the device page.

The simulator terminal reported that worker `000000` started and was listening for connection requests on a dynamically selected local port (`127.0.0.1:46423` in the observed run).

The UI also displayed a ping error for `127.0.0.1`. This is a separate ping check; it does not negate the successful Inform and online status shown by GenieACS.

## Data models: TR-098 and TR-181

TR-069/CWMP defines the communication protocol between a CPE and an ACS. TR-098 and TR-181 define data models: the parameter and object hierarchies exposed by a device.

- TR-098 commonly uses the `InternetGatewayDevice.` root.
- TR-181 Device:2 commonly uses the `Device.` root.

The simulator's supplied file, `data_model_202BC1-BM632w-8KA8WA1151100043.csv`, starts with the columns:

`Parameter,Object,Writable,Value,Value type`

Its root object is `InternetGatewayDevice`, so this supplied profile uses a TR-098-style hierarchy. The file contains 1007 lines including the header. It also includes Huawei-specific extensions, such as `X_HUAWEI_PortalManagement` and `X_HUAWEI_ServiceManage`.

The simulator parses CSV data into a JavaScript device representation; it also supports JSON data-model files. A different profile must match the simulator's expected format and accurately describe the intended objects, parameters, values, types, and writable flags. A data-model file alone does not reproduce every vendor-specific behaviour: the simulator's JavaScript code controls how the simulated CPE responds to management operations.

## Repository structure

The deployment files in this repository include:

- `Dockerfile` — builds a custom GenieACS image from the GenieACS npm package.
- `docker-compose.yml` — defines MongoDB and the four GenieACS services.
- `.gitignore` — excludes local secrets and generated files.

The simulator is currently kept in a separate local directory/repository. Lab notes and screenshots can be added as the project grows.

## Security

This project is intended for local learning and testing.

- Do not expose the lab ports directly to the public internet.
- Never commit `.env`, JWT secrets, passwords, tokens, or private keys.
- Do not publish real subscriber identifiers, customer configurations, or production device data.
- Use synthetic test data and review screenshots before publishing.
- Review changes before committing:

```bash
git status
git diff
git diff --cached
```

## References

- [GenieACS documentation](https://docs.genieacs.com/)
- [GenieACS source repository](https://github.com/genieacs/genieacs)
- [genieacs-sim source repository](https://github.com/zaidka/genieacs-sim)
- [Broadband Forum](https://www.broadband-forum.org/)

## License

MIT
