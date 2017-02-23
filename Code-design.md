NSTAT leverages the conciseness and flexibility of Python to quickly prototype
and integrate new functionality. Its design approach aims at not centralizing
the overall test complexity within a single entity, but distributing it across:

- the **test configuration**
- the **test code** itself
- the network controllers/emulators **handling logic**
- the network monitor **handling logic**

The current NSTAT version has strived to keep most test cases as generic and
 independent from specific implementations as possible, yet there are some cases
 that have been developed with specific controller implementations in mind
 and are therefore tightly coupled to them. Specifically, many test cases make
 use of functionality and APIs provided by the OpenDaylight controller, such as
 acquiring information from its operational DataStore or changing the statistics
 requesting interval.

 Currently NSTAT provides handling logic for the following components:
*  [OpenDaylight Boron SR2](https://nexus.opendaylight.org/content/groups/public/org/opendaylight/integration/distribution-karaf/0.5.2-Boron-SR2/distribution-karaf-0.5.2-Boron-SR2.zip) controller
*  [OpenDaylight Boron](https://nexus.opendaylight.org/content/groups/public/org/opendaylight/integration/distribution-karaf/0.5.0-Boron/distribution-karaf-0.5.0-Boron.zip) controller
*  [OpenDaylight Beryllium SR3](https://nexus.opendaylight.org/content/repositories/public/org/opendaylight/integration/distribution-karaf/0.4.3-Beryllium-SR3/distribution-karaf-0.4.3-Beryllium-SR3.zip) controller
*  [OpenDaylight Beryllium](https://nexus.opendaylight.org/content/groups/public/org/opendaylight/integration/distribution-karaf/0.4.0-Beryllium/distribution-karaf-0.4.0-Beryllium.zip) controller
*  [OpenDaylight Lithium SR3](https://nexus.opendaylight.org/content/groups/public/org/opendaylight/integration/distribution-karaf/0.3.3-Lithium-SR3/distribution-karaf-0.3.3-Lithium-SR3.zip) controller
*  [OpenDaylight Lithium SR2](https://nexus.opendaylight.org/content/groups/public/org/opendaylight/integration/distribution-karaf/0.3.2-Lithium-SR2/distribution-karaf-0.3.2-Lithium-SR2.zip) controller
*  [OpenDaylight Lithium SR1](https://nexus.opendaylight.org/content/groups/public/org/opendaylight/integration/distribution-karaf/0.3.1-Lithium-SR1/distribution-karaf-0.3.1-Lithium-SR1.zip) controller
*  [OpenDaylight Helium SR3](https://nexus.opendaylight.org/content/groups/public/org/opendaylight/integration/distribution-karaf/0.2.3-Helium-SR3/distribution-karaf-0.2.3-Helium-SR3.zip) controller
*  [MT-Cbench](https://github.com/intracom-telecom-sdn/mtcbench) emulator
*  [Multinet](https://github.com/intracom-telecom-sdn/multinet) emulator


## Controller handling logic

Currently the supported controller is OpenDaylight. There is a common API in
the controller handling logic, followed by all versions of this controller.
Next, we describe this common API logic for the controller handlers.

1. **Build handler**:
    - expected behaviour: builds the controller
    - prereqs: should be executable
    - input arguments: none
    - exit status: `0` in case of success, `non-zero` otherwise
1. **Start handler**:
    - expected behaviour: starts the controller so that a switch can connect to
      it
    - prereqs: should be executable
    - input arguments: none
    - exit status: `0` in case of success, `non-zero` otherwise
1. **Stop handler**:
    - expected behaviour: stops the controller so that no switch can connect to
      it
    - prereqs: should be executable
    - input arguments: none
    - exit status: `0` in case of success, `non-zero` otherwise
1. **Status handler**:
    - expected behaviour: queries the controller status
    - prereqs: should be executable
    - input arguments: none
    - output: `1` if controller is running, `0` otherwise
    - exit status: not checked
1. **Cleanup handler**:
    - expected behaviour: cleans-up any files produced during build
    - prereqs: should be executable
    - input arguments: none
    - exit status: `0` in case of success, `non-zero` otherwise
1. **Statistics handler**:
    - expected behaviour: changes controller statistics interval
    - prereqs: should be executable
    - input arguments: statistic period (in milliseconds)
    - exit status: not checked
1. **Configure controller for flow modifications handler**:
    - expected behaviour: changes controller configuration files in order to
    achieve mac-to-mac flow installation for Packet_INs with ARP payload.
      - `<controller base dir>/etc/opendaylight/karaf/54-arphandler.xml`:
      changes the value of key `is-proactive-flood-mode` from `true` to `false`.
      - `<controller base dir>/etc/opendaylight/karaf/58-l2switchmain.xml`:
      changes the values of keys `reactive-flow-idle-timeout` and
      `reactive-flow-hard-timeout` to 1.
    - prereqs: should be executable
    - input arguments: no input arguments required
    - exit status: not checked

## Code structure

| Path                                                       | Description                                                                          |
|:-----------------------------------------------------------|:--------------------------------------------------------------------------------|
| `controllers/`                                             | handlers for various controller implementations |
| `controllers/<controller>/`                                | handlers for the `<controller>` defined in folder name. Contains the `build` and `clean` handlers, that clones the [nstat-sdn-controllers](https://github.com/intracom-telecom-sdn/nstat-sdn-controllers) and clean up the folder to its initial state respectively. |
| `deploy/`                                                  | various deployment methods of `NSTAT` testing environment |
| `deploy/docker`                                            | deployment of `NSTAT` testing environment, with [docker containers](https://www.docker.com/) |
| `deploy/docker/proxy`                                      | [docker containers](https://www.docker.com/) with proxy support, in case host uses a proxy |
| `deploy/docker/no_proxy`                                   | [docker containers](https://www.docker.com/) without proxy support |
| `deploy/packer`                                            | deploy an iso image with all necessary tools for `NSTAT` testing environment with the use of [packer](https://www.packer.io/) |
| `deploy/vagrant                                            | deploy `NSTAT` environment with the use of [Vagrant](https://www.vagrantup.com/) |
| `docs/`                                                    | automated documentation builder, [ReadTheDocks](http://nstat.readthedocs.io/en/latest/?badge=latest) |
| `emulators/`                                               | handlers/implementation for various SB/NB emulators or generators |
| `emulators/mt_cbench/`                                     | handlers for MT-Cbench |
| `emulators/multinet/`                                      | handlers and implementation for Multinet custom topologies |
| `emulators/nb_generator/`                                  | handlers and implementation for NB flow generator |
| `jenkins_jobs/`                                            | Jenkins Jobs Builder (JJB) jobs specifications|
| `monitors`                                                 | monitoring tools of controller interfaces. Currently there is only one monitoring tool, `oftraf` (see next for details) |
| `monitors/oftraf/`                                         | handlers for [oftraf](https://github.com/intracom-telecom-sdn/oftraf). Statistic report tool which filters OpenFlow packets from a network interface|
| `stress_test/`                                             | test implementations and configurations|
| `stress_test/sample_test_confs/`                           | JSON configuration files for sample functional end to end tests|
| `stress_test/sample_test_confs/<controller>/`              | JSON configuration files for sample functional end to end tests using <controller> defined in folder name|
| `stress_test/stress_test_confs/`                           | JSON configuration files for large-scale stress tests |
| `stress_test/stress_test_confs/<controller>/`              | JSON configuration files for large-scale stress tests using <controller> defined in folder name|
| `util/`                                                    | generic Python utility functions|
| `util/unitests/`                                           | unit tests for generic Python utility functions|

### Test implementation under stress test folder

NSTAT supports the stress test scenarios presented at the [main wiki](https://github.com/intracom-telecom-sdn/nstat/wiki/nstat).
A single scenario is implemented in file `test_run.py`, as a method of the `TestRun` class.

The initiation of `TestRun` instance and the execution of the desired test scenario,
from the

The correspondence between NSTAT scenarios and implementation is shown below:


### OpenDaylight Beryllium/Lithium SR1/Lithium SR2/Lithium SR3/Helium SR3 handlers

The folders `controllers/odl_*` contain the
following handlers for various releases of the OpenDaylight controller:

- `build.sh`: downloads (if not already existing under `/opt`) and extracts in
  the same directory the zip file of the pre-built distribution
- `change_stats_period.py`: changes controller statistics interval
- `clean.sh`: removes files extracted from `build.sh`
- `controller_flowmods_configure`: sets the he minimum idle and hard flow timeouts in
   the controller's configuration file `58-l2switchmain.xml` and unsets proactive
   flow mod  within `54-arphandler.xml` controller's configuration file. Handler
   used for `sb_active_scalability` tests.
- `start.sh`:starts OpenDaylight controller and installs necessary features to
  perform tests using MT-Cbench/Multinet
- `start_no_dlux.sh`: same as `start.sh` but without installing the DLUX feature
- `start_droptestDS.sh`: starts OpenDaylight with `drop-test` feature
  in "DataStore mode" for testing with MT-Cbench emulator
- `start_droptestRPC.sh`: starts OpenDaylight controller with `drop-test`
  feature in "RPC mode" for testing with MT-Cbench emulator
- `status.sh`: queries controller's status. Returns:
  1. `1` if the controller is up and running successfully
  2. `0` otherwise
- `stop.sh`: stops the controller

