NSTAT leverages the conciseness and flexibility of Python to quickly prototype
and integrate new functionality. Its design approach aims at not centralizing
the overall test complexity within a single entity, but distributing it across:

- the **test configuration**
- the **test code** itself
- the network controllers/emulators (northbound/southbound) **handling logic**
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
*  [OFTraf](https://github.com/intracom-telecom-sdn/oftraf) openflow traffic monitor tool
*  [NorthBound Emulator](https://github.com/intracom-telecom-sdn/nstat-nb-emulator)


## Controller/Emulators handling logic

There is a common API in all NSTAT nodes handling logic (SouthBound/NorthBound
emulator node), Controller node. Next, we describe this common API logic for all
handlers. Since all NSTAT nodes (Controllers, SouthBound, NorthBound emulators)
are stored and maintained in different repositories, NSTAT just needs to get
this software on its own workspace and clean it when the test execution is over.
For that reason, under ``/controllers/...`` and ``/emulators/...`` directories
all necessary build/clean handlers are stored

1. **Build handler**: ``./build.sh``
    - expected behaviour: builds the controller
    - prereqs: should be executable
    - input arguments: none
    - exit status: `0` in case of success, `non-zero` otherwise
1. **Clean handler**: ``./clean.sh``
    - expected behaviour: starts the controller so that a switch can connect to
      it
    - prereqs: should be executable
    - input arguments: none
    - exit status: `0` in case of success, `non-zero` otherwise


## Code structure

| Path                                                       | Description                                                                          |
|:-----------------------------------------------------------|:--------------------------------------------------------------------------------|
| `controllers/`                                             | handlers for various controller implementations|
| `controllers/<controller>/`                                | handlers for the `<controller>` defined in folder name|
| `deploy/docker/`                                           | Dockerfiles for nstat node image, to build cont|
| `deploy/docker/no_proxy`                                   | Dockerfile for nstat node image (standard Dockerfile to be used) |
| `deploy/docker/proxy`                                      | Dockerfile for nstat node image if user is sitting behing a proxy|
| `deploy/packer/`                                           | |
| `deploy/vagrant/`                                          | Vagrantfiles for NSTAT VM image provisioning|
| `deploy/vagrant/base/`                                     | Vagrantfile for building NSTAT base image|
| `deploy/vagrant/packaged_multi/`                           | Vagrantfile for bringing up two NSTAT VM instances|
| `docs/`                                                    | |
| `emulators/`                                               | handlers/implementation for various SB/NB emulators or generators|
| `emulators/mt_cbench/`                                     | handlers for MT-Cbench|
| `emulators/multinet/`                                      | handlers and implementation for Multinet custom topologies|
| `emulators/nb_emulator/`                                   | handlers and implementation for NB flow generator |
| `jenkins_jobs/`                                            | Jenkins Jobs Builder (JJB) jobs specifications|
| `monitors/oftraf/`                                         | handlers for [oftraf](https://github.com/intracom-telecom-sdn/oftraf). Statistic report tool which filters OpenFlow packets from a network interface|
| `stress_test/`                                             | test implementations and configurations|
| `stress_test/sample_test_confs/`                           | JSON configuration files for sample functional end to end tests|
| `stress_test/sample_test_confs/<controller>/`              | JSON configuration files for sample functional end to end tests using <controller> defined in folder name|
| `stress_test/stress_test_confs/`                           | JSON configuration files for large-scale stress tests |
| `stress_test/stress_test_confs/<controller>/`              | JSON configuration files for large-scale stress tests using <controller> defined in folder name|
| `util/`                                                    | generic Python utility functions|
| `util/unitests/`                                           | unit tests for generic Python utility functions|

