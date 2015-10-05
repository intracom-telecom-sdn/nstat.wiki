# Code Design

NSTAT leverages the conciseness and flexibility of Python to quickly prototype
and integrate new functionality. Its design approach aims at not centralizing
the overall test complexity within a single entity, but distributing it across:
- the **test code** itself
- the **test configuration**
- the controllers/generators **handling logic**

The current NSTAT version has strived to keep most test cases as generic and
independent from specific implementations as possible, yet there are some cases
that have been developed with specific controller or generator implementations
in mind and therefore are bound to them.

Specifically:
- the generator binding logic has been designed for
  *  Cbench
  *  MT-Cbench
  *  Mininet
  generators. This binding logic has been implemented by means of generator run
  handlers which adopt the command line interface provided
  by Cbench/MT-Cbench and the low level Mininet API, see
   [Understanding the Mininet API](https://github.com/mininet/mininet/wiki/Introduction-to-Mininet#apilevels).
- the controller binding logic has been designed for
  *  Opendaylight Helium SR3 /Lithium SR1
since many test cases are coupled with Opendaylight, see [nstat.](https://github.com/intracom-telecom-sdn/nstat/wiki/nstat)
Controller binding logic is implemented again through specific handlers
implementing certain actions, all of which are listed below.


## Controller handlers operation

Controller handlers' operation is presented below:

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
    - expected behaviour: changes controller statistics period interval
    - prereqs: should be executable
    - input arguments: statistic period [`ms`]
    - exit status: not checked

In future releases, all above limitations relevant to implementation
dependencies for controller/generator handling logic are planned to be raised by
transferring these dependencies from test code to controller/generator handling
code.

## Code structure

| Path                                | Description                                      |
|:------------------------------------|:-------------------------------------------------|
| `controllers/`                      | handlers for various controller implementations |
| `controllers/odl_helium_sr3_pb/`    | handlers for OpenDaylight Helium SR3 (prebuilt version) |
| `controllers/odl_lithium/`          | handlers for OpenDaylight Lithium SR1 (prebuilt version) |
| `emulators/`                        | handlers/implementation for various generator implementations |
| `emulators/mt_cbench/`              | handlers and implementation for MT-Cbench |
| `emulators/cbench/`                 | handlers and implementation for Cbench |
| `emulators/mininet/`                | handlers and implementation for Mininet custom topologies |
| `jenkins_jobs/`                     | jenkins jobs yaml description of functional and stress tests|
| `jenkins_jobs/common/`              | shell scripts for jenkins jobs pre/post actions |
| `jenkins_jobs/sample_test_jobs/`    | yaml description of jenkins jobs: functional tests|
| `jenkins_jobs/stress_test_jobs/`    | yaml description of jenkins jobs: stress tests |
| `stress_test/`                      | test implementations and test configurations |
| `stress_test/stress_test_confs/`    | configurations json file for large-scale testing |
| `stress_test/sample_test_confs/`    | configuration json files for functional testing |
| `stress_test/stress_test_results/`  | result json files for large-scale testing |
| `util/`                             | generic Python utility functions |
| `util/unitests/`                    | unit tests for generic Python utility functions |
| `vagrant/`                          | vagrant files for NSTAT VM provisioning |
| `vagrant/base/`                     | vagrant file for creating a base box (out of 'ubuntu/trusty64') with all NSTAT dependencies |
| `vagrant/packaged/`                 | vagrant file for creating a box out of base box|
| `vagrant/packaged_multi/`           | vagrant file for creating two boxes out of base box|



### Test implementation under stress test folder

Tests supported by NSTAT are presented at
[nstat page](https://github.com/intracom-telecom-sdn/nstat/wiki/nstat) and
implemented by the modules below

| file                                | description                                       |
|:------------------------------------|:--------------------------------------------------|
| `stress_test/sb_active_cbench.py`   | northbound idle test with Cbench implementation   |
| `stress_test/sb_idle_cbench.py`     | southbound idle test with Cbench implementation   |
| `stress_test/sb_idle_mininet.py`    | southbound idle test with Mininet implementation  |
| `stress_test/nb_active_mininet.py`  | northbound tests with Mininet implementation      |

The correspondence between NSTAT modules and test types and  is shown below

| file                                | test type                      |
|:------------------------------------|:-------------------------------|
| `stress_test/sb_active_cbench.py`   |  sb_active_scalability_cbench  |
|                                     |  sb_active_scalability_mtcbench|
|                                     |  sb_active_stability_cbench    |
|                                     |  sb_active_stability_mtcbench  |

| file                                | test type                       |
|:------------------------------------|:--------------------------------|
| `stress_test/sb_idle_cbench.py`     | sb_idle_scalability_cbench      |
|                                     | sb_idle_scalability_mtcbench    |


| file                                | test type                       |
|:------------------------------------|:--------------------------------|
| `stress_test/sb_idle_mininet.py`    | sb_idle_scalability_mininet     |


| file                                | test type                       |
|:------------------------------------|:--------------------------------|
| `stress_test/nb_active_mininet.py`  | nb_active_scalability_mininet   |


### OpenDaylight Lithium SR1/Helium SR3 handlers

The folder `controllers/odl_helium_sr3_pb` and `controllers/odl_lithium_sr1_pb`
contain the following handlers for `OpenDaylight Helium SR3` and
`OpenDaylight Lithium SR1` respectively.

- `build.sh`: downloads (if not already existing under `/opt`) and extracts in
  the same directory (i.e `odl_lithium_sr1_pb`) the `*.zip` file of pre-built
  distribution.
- `change_stats_period.py`: changes controller statistics period interval.
- `clean.sh`: removes files extracted from `build.sh`.
- `start_droptestDS.sh`: starts OpenDaylight controller with `drop-test` feature
  in "DataStore mode" for testing with Cbench/MT-Cbench generator.
- `start_droptestRPC.sh`: starts OpenDaylight controller with `drop-test`
  feature in "RPC mode" for testing with Cbench/MT-Cbench generator.
- `start_no_dlux.sh`: same as `start.sh` but without installing the `DLux`
feature
- `start.sh`:starts OpenDaylight controller and installs necessary features to
perform tests using `Mininet`.
- `status.sh`: queries controller's status.
- `stop.sh`: stops the controller.
