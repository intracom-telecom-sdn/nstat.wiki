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
    - expected behaviour: changes controller default ```proactive``` mode to
    __false__ so that FlowMod messages are initiated from the controller
    - prereqs: should be executable
    - input arguments:
    - exit status: not checked

## Code structure

| Path                                                       | Description                                                                          |
|:-----------------------------------------------------------|:--------------------------------------------------------------------------------|
| `controllers/`                                             | handlers for various controller implementations|
| `controllers/odl_beryllium_pb/`                            | handlers for OpenDaylight Beryllium (prebuilt version)|
| `controllers/odl_beryllium_rc2_pb/`                        | handlers for OpenDaylight Beryllium RC2 (prebuilt version)|
| `controllers/odl_helium_sr3_pb/`                           | handlers for OpenDaylight Helium SR3 (prebuilt version)|
| `controllers/odl_lithium_srX_pb/`                          | handlers for OpenDaylight Lithium SRX (prebuilt version)|
| `emulators/`                                               | handlers/implementation for various SB/NB emulators or generators|
| `emulators/mt_cbench/`                                     | handlers for MT-Cbench|
| `emulators/multinet/`                                      | handlers and implementation for Multinet custom topologies|
| `emulators/nb_generator/`                                  | handlers and implementation for NB flow generator |
| `jenkins_jobs/`                                            | Jenkins Jobs Builder (JJB) jobs specifications|
| `jenkins_jobs/common/`                                     | shell scripts for Jenkins jobs pre/post actions|
| `jenkins_jobs/sample_test_jobs/`                           | JJB jobs specifications for functional tests|
| `jenkins_jobs/sample_test_jobs/sample_tests_beryllium_rc2` | JJB jobs specifications for functional tests using OpenDaylight Beryllium RC2|
| `jenkins_jobs/sample_test_jobs/sample_tests_lithium_sr3`   | JJB jobs specifications for functional tests using OpenDaylight Lithium SR3|
| `jenkins_jobs/stress_test_jobs/`                           | JJB jobs specifications for stress tests|
| `jenkins_jobs/stress_test_jobs/stress_tests_beryllium`     | JJB jobs specifications for stress tests using OpenDaylight Beryllium|
| `jenkins_jobs/stress_test_jobs/stress_tests_beryllium_rc2` | JJB jobs specifications for stress tests using OpenDaylight Beryllium RC2|
| `jenkins_jobs/stress_test_jobs/stress_tests_helium_sr3`    | JJB jobs specifications for stress tests using OpenDaylight Helium SR3 |
| `jenkins_jobs/stress_test_jobs/stress_tests_lithium_sr1`   | JJB jobs specifications for stress tests using OpenDaylight Lithium SR1|
| `jenkins_jobs/stress_test_jobs/stress_tests_lithium_sr2`   | JJB jobs specifications for stress tests using OpenDaylight Lithium SR2|
| `jenkins_jobs/stress_test_jobs/stress_tests_lithium_sr3`   | JJB jobs specifications for stress tests using OpenDaylight Lithium SR3|
| `monitors/oftraf/`                                         | handlers for [oftraf](https://github.com/intracom-telecom-sdn/oftraf). Statistic report tool which filters OpenFlow packets from a network interface|
| `stress_test/`                                             | test implementations and configurations|
| `stress_test/sample_test_confs/`                           | JSON configuration files for sample functional end to end tests|
| `stress_test/sample_test_confs/beryllium`                  | JSON configuration files for sample functional end to end tests using OpenDaylight Beryllium|
| `stress_test/sample_test_confs/beryllium_rc2`              | JSON configuration files for sample functional end to end tests using OpenDaylight Beryllium RC2|
| `stress_test/sample_test_confs/lithium_sr3`                | JSON configuration files for sample functional end to end tests using OpenDaylight Lithium SR3|
| `stress_test/stress_test_confs/`                           | JSON configuration files for large-scale stress tests |
| `stress_test/stress_test_confs/beryllium`                  | JSON configuration files for large-scale stress tests using Beryllium    |
| `stress_test/stress_test_confs/beryllium_rc2`              | JSON configuration files for large-scale stress tests using Beryllium RC2|
| `stress_test/stress_test_confs/helium_sr3`                 | JSON configuration files for large-scale stress tests using Helium SR3   |
| `stress_test/stress_test_confs/lithium_sr1`                | JSON configuration files for large-scale stress tests using Lithium SR1  |
| `stress_test/stress_test_confs/lithium_sr2`                | JSON configuration files for large-scale stress tests using Lithium SR2  |
| `stress_test/stress_test_confs/lithium_sr3`                | JSON configuration files for large-scale stress tests using Lithium SR3  |
| `stress_test/stress_test_results/`                         | JSON results from representative large-scale stress tests|
| `util/`                                                    | generic Python utility functions|
| `util/unitests/`                                           | unit tests for generic Python utility functions|
| `vagrant/`                                                 | Vagrantfiles for NSTAT VM image provisioning|
| `vagrant/base/`                                            | Vagrantfile for building NSTAT base image|
| `vagrant/packaged_multi/`                                  | Vagrantfile for bringing up two NSTAT VM instances|


### Test implementation under stress test folder

NSTAT supports the stress test scenarios presented at the [main wiki](https://github.com/intracom-telecom-sdn/nstat/wiki/nstat).
A single scenario is implemented by a specific *test implementation*. Yet, the
same implementation might provide more than one scenarios.

The correspondence between NSTAT scenarios and implementation is shown below:


| Test implementation                             | Test scenario                     |
|:------------------------------------------------|:--------------------------------- |
| `stress_test/nb_active_scalability_mininet.py`  |   `nb_active_scalability_mininet` |
| `stress_test/nb_active_scalability_multinet.py` |   `nb_active_scalability_multinet`|
| `stress_test/sb_active_scalability_cbench.py`   |   `sb_active_scalability_cbench`  |
| `stress_test/sb_active_scalability_multinet.py` |   `sb_active_scalability_multinet`|
| `stress_test/sb_active_stability_cbench.py`     |   `sb_active_stability_cbench`    |
| `stress_test/sb_idle_scalability_cbench.py`     |   `sb_idle_scalability_cbench`    |
| `stress_test/sb_idle_scalability_mininet.py`    |   `sb_idle_scalability_mininet`   |
| `stress_test/sb_idle_scalability_multinet.py`   |   `sb_idle_scalability_multinet`  |
| `stress_test/sb_idle_stability_multinet.py`     |   `sb_idle_stability_multinet`    |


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
  perform tests using Mininet/Multinet
- `start_no_dlux.sh`: same as `start.sh` but without installing the DLUX feature
- `start_droptestDS.sh`: starts OpenDaylight with `drop-test` feature
  in "DataStore mode" for testing with MT-Cbench emulator
- `start_droptestRPC.sh`: starts OpenDaylight controller with `drop-test`
  feature in "RPC mode" for testing with MT-Cbench emulator
- `status.sh`: queries controller's status. Returns:
  1. `1` if the controller is up and running successfully
  2. `0` otherwise
- `stop.sh`: stops the controller

