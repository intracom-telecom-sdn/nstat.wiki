# Code Design

NSTAT leverages the conciseness and flexibility of Python to quickly prototype
and integrate new functionality. Its design approach aims at not centralizing
the overall test complexity within a single entity, but distributing it across:
- the **test code** itself
- the **test configuration**
- the controllers/generators **handling logic**

The current NSTAT version has strived to keep most test cases as generic and
 independent from specific implementations as possible, yet there are some cases
 that have been developed with specific controller implementations in mind
 and are therefore tightly coupled to them. Specifically, many test cases make
 use of functionality and APIs provided by the OpenDaylight controller, such as
 acquiring information from its operational DataStore or changing the statistics
 requesting interval.

## Controller handling logic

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

In future releases, all above limitations relevant to implementation
dependencies for controller/generator handling logic are planned to be raised by
transferring these dependencies from test code to controller/generator handling
code.

## Code structure

| Path                                                     | Description                                                                          |
|:---------------------------------------------------------|:-------------------------------------------------------------------------------------|
| `controllers/`                                           | handlers for various controller implementations                                      |
| `controllers/odl_helium_sr3_pb/`                         | handlers for OpenDaylight Helium SR3 (prebuilt version)                              |
| `controllers/odl_lithium_sr1_pb/`                        | handlers for OpenDaylight Lithium SR1 (prebuilt version)                             |
| `controllers/odl_lithium_sr2_pb/`                        | handlers for OpenDaylight Lithium SR2 (prebuilt version)                             |
| `controllers/odl_lithium_sr3_pb/`                        | handlers for OpenDaylight Lithium SR3 (prebuilt version)                             |
| `emulators/`                                             | handlers/implementation for various SouthBound emulators                             |
| `emulators/mininet/`                                     | handlers and implementation for Mininet custom topologies                            |
| `emulators/mt_cbench/`                                   | handlers and implementation for MT-Cbench                                            |
| `emulators/nb_generator/`                                | handlers and Northbound traffic generator implementation for sending Northbound RESTCALLS to the controller, to perform flow operations on the connected switches (add new flows/delete existing flows) |
| `jenkins_jobs/`                                          | Jenkins Jobs Builder (JJB) jobs specifications                                       |
| `jenkins_jobs/common/`                                   | shell scripts for Jenkins jobs pre/post actions                                      |
| `jenkins_jobs/sample_test_jobs/`                         | JJB jobs specifications for functional tests                                         |
| `jenkins_jobs/sample_test_jobs/sample_tests_localhost`   | JJB jobs specifications for functional tests (multinode execution: localhost)        |
| `jenkins_jobs/sample_test_jobs/sample_tests_remote   `   | JJB jobs specifications for functional tests (multinode execution: individual VMs)   |
| `jenkins_jobs/stress_test_jobs/`                         | JJB jobs specifications for stress tests                                             |
| `jenkins_jobs/stress_test_jobs/stress_tests_helium_sr3`  | JJB jobs specifications for stress tests with Helium SR3 prebuilt                    |
| `jenkins_jobs/stress_test_jobs/stress_tests_lithium_sr1` | JJB jobs specifications for stress tests Lithium SR1 prebuilt                        |
| `jenkins_jobs/stress_test_jobs/stress_tests_lithium_sr2` | JJB jobs specifications for stress tests Lithium SR2 prebuilt                        |
| `jenkins_jobs/stress_test_jobs/stress_tests_lithium_sr3` | JJB jobs specifications for stress tests Lithium SR3 prebuilt                        |
| `stress_test/`                                           | test implementations and configurations                                              |
| `stress_test/sample_test_confs/`                         | JSON configuration files for sample functional end to end tests                      |
| `stress_test/stress_test_confs/`                         | JSON configuration files for large-scale stress tests                                |
| `stress_test/stress_test_confs/helium_sr3`               | JSON configuration files for large-scale stress tests with Helium SR3 prebuilt       |
| `stress_test/stress_test_confs/lithium_sr1`              | JSON configuration files for large-scale stress tests with Lithium SR1 prebuilt      |
| `stress_test/stress_test_confs/lithium_sr2`              | JSON configuration files for large-scale stress tests with Lithium SR2 prebuilt      |
| `stress_test/stress_test_confs/lithium_sr3`              | JSON configuration files for large-scale stress tests with Lithium SR3 prebuilt      |
| `stress_test/stress_test_results/`                       | JSON results from representative large-scale stress tests                            |
| `stress_test/stress_test_results/helium_sr3`             | JSON results from representative large-scale stress tests with Helium SR3 prebuilt   |
| `stress_test/stress_test_results/lithium_sr1`            | JSON results from representative large-scale stress tests with Lithium SR1 prebuilt  |
| `util/`                                                  | generic Python utility functions                                                     |
| `util/unitests/`                                         | unit tests for generic Python utility functions                                      |
| `vagrant/`                                               | Vagrantfiles for NSTAT VM image provisioning                                         |
| `vagrant/base/`                                          | Vagrantfile for building NSTAT base image                                            |
| `vagrant/node_cbench/`                                   | Vagrantfile for bringing up a single node_cbench instance                            |
| `vagrant/node_controller/`                               | Vagrantfile for bringing up a single node_controller instance                        |
| `vagrant/node_mininet/`                                  | Vagrantfile for bringing up a single node_mininet instance                           |
| `vagrant/node_nb_generator/`                             | Vagrantfile for bringing up a single node_nb_generator instance                      |
| `vagrant/node_nstat/`                                    | Vagrantfile for bringing up a single node_nstat instance                             |
| `vagrant/packaged/`                                      | Vagrantfile for bringing up a single NSTAT VM instance                               |
| `vagrant/packaged_multi/`                                | Vagrantfile for bringing up two NSTAT VM instances                                   |



### Test implementation under stress test folder

NSTAT supports the stress test scenarios presented at the [main wiki](https://github.com/intracom-telecom-sdn/nstat/wiki/nstat).
A single scenario is implemented by a specific *test implementation*. Yet, the
same implementation might provide more than one scenarios.

The correspondence between NSTAT scenarios and implementation is shown below:


| Test implementation                 | Test scenario                       |
|:------------------------------------|:-------------------------------     |
| `stress_test/sb_active_cbench.py`   |   `sb_active_scalability_mtcbench`  |
|                                     |   `sb_active_stability_mtcbench`    |
| `stress_test/sb_idle_cbench.py`     |   `sb_idle_scalability_mtcbench`    |
| `stress_test/sb_idle_mininet.py`    |   `sb_idle_scalability_mininet`     |
| `stress_test/nb_active_mininet.py`  |   `nb_active_scalability_mininet`   |


### OpenDaylight Lithium SR1/Lithium SR2/Lithium SR3/Helium SR3 handlers

The folders `controllers/odl_helium_sr3_pb`,~`controllers/odl_lithium_sr1_pb`,~
`controllers/odl_lithium_sr2_pb`,~`controllers/odl_lithium_sr3_pb` contain the
following handlers for OpenDaylight Helium SR3, OpenDaylight Lithium SR1
, OpenDaylight Lithium SR2 and OpenDaylight Lithium SR3 respectively.

- `build.sh`: downloads (if not already existing under `/opt`) and extracts in
  the same directory the zip file of the pre-built distribution
- `change_stats_period.py`: changes controller statistics interval
- `clean.sh`: removes files extracted from `build.sh`
- `start.sh`:starts OpenDaylight controller and installs necessary features to
  perform tests using Mininet. In the features installed with this handler the
   Dlux OpenDaylight feature is installed. This is done for debugging purposes.
- `start_no_dlux.sh`: same as `start.sh` but without installing the DLUX feature to
  perform tests using Mininet.
- `start_droptestDS.sh`: starts OpenDaylight with `drop-test` feature
  in "DataStore mode", for testing with MT-Cbench generator
- `start_droptestRPC.sh`: starts OpenDaylight controller with `drop-test`
  feature in "RPC mode" for testing with MT-Cbench generator
- `status.sh`: queries controller's status. Returns:
  1. `1` if the controller is up and running successfully
  2. `0` otherwise
- `stop.sh`: stops the controller

### Multinode test execution

In this release of NSTAT, distributed execution support is added. At this
point in the release 1.2 the deployment of nodes, on which NSTAT will run,
must be made manually. We have distinguish five different node types.

1. **node_nstat**: the node where the orchestration logic of NSTAT will be
   executed and where results, reports and logs are gathered.
2. **node_controller**: the node where the controller will run
3. **node_cbench**: the node where
   [MT-Cbench traffic generator](https://github.com/intracom-telecom-sdn/nstat/wiki/MT-Cbench)
   will run
4. **node_mininet**: the node where
   [Mininet topology generator](https://github.com/intracom-telecom-sdn/nstat/wiki/Mininet-custom-topologies)
   will run
5. **node_nb_generator**: the node where
   [Northbound traffic generator](https://github.com/intracom-telecom-sdn/nstat/wiki/Controller-northbound-generator)
   will run

The implementation of NSTAT gives flexibility on the execution scheme that
someone will decide to follow. For example, according to the configuration
(see stress test pages),NSTAT could monolithically run on a single node,
or controller could run separately on a dedicated node and all the rest
components (MT-Cbench traffic generator, mininet topology generator,
Northbound traffic generator) on another one.

All the above nodes must have a common user with the ability to run root
privileged commands passwordless and a common folder path, in which NSTAT is
cloned from the git repository. In future releases
[Automated node management and orchestration](https://github.com/intracom-telecom-sdn/nstat/wiki/Future-releases)
will be implemented.

For a quick deployment of NSTAT nodes on Virtualbox VMs,
[vagrant](https://www.vagrantup.com/) scripts are provided for each of the
mentioned nodes. Also the provisioning script in folder
[vagrant/base/provisioning](https://github.com/intracom-telecom-sdn/nstat/tree/master/vagrant/base/provisioning)
 could be used for custom nodes implementation. More details about how to use
 these scripts, can be found in the
 [installation](https://github.com/intracom-telecom-sdn/nstat/wiki/Installation)
 page.