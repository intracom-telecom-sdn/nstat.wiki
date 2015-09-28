# NSTAT features

## Release 1.1 (["Eunomia"](http://en.wikipedia.org/wiki/15_Eunomia)) features


- **Custom Mininet topologies**: At the input test configuration step, the user
is now able to determine the creation of three different network topologies
(disconnected, linear, mesh) when running stress tests with Mininet, see
[mininet_custom_topologies](https://github.com/intracom-telecom-sdn/nstat/wiki/Mininet-custom-topologies). The
rationale is that these topologies act as *levels* regarding the
communication complexity (number of transmitted messages) of topology-related
messages (e.g. LLDP), and therefore further investigation of the controller's
performance can be achieved.

- **NB stress-test implementation**: new test scripts have been implemented
supporting stressing of controller's northbound interface. Further details can
be found at [Northbound active scalability tests with Mininet](https://github.com/intracom-telecom-sdn/nstat/wiki/Northbound-active-scalability-mininet)


- **NB stress-test configurations**: new JSON files that contain all
configuration keys for northbound test-cases.

- **Vagrant setup environment**: new vagrant scripts are provided supporting
the use of NSTAT within a standalone virtual machine including all necessary
NSTAT dependencies. This feature prevents users from polluting their hosts
machines with redundant packages/installation when testing with NSTAT.

- **Fully automated, end-to-end testing**: The key components in NSTAT tests
are the SDN controller and the southbound OpenFlow traffic generator. NSTAT is
responsible for automating and sequencing every single step of the testing
procedure, including:
    - *component lifecycle management* and *orchestration*: build, start,
      stop, etc., and synchronize the controller and generator
    - *test dimensioning*: iterate the test over a large space of experimental
      parameters
    - *online monitoring and sampling*: additional threads are being launched
      in the background to monitor component progress and collect performance
      results and runtime statistics
    - *reporting*: report generation and result plotting

| NSTAT features                                   |
|--------------------------------------------------|
| ![NSTAT features](images/nstat_architecture.png) |


- **Exhaustive stress testing**: within a single run, NSTAT repeats the test
over an extensive experimental space defined by the cartesian product of all
iterable test configuration parameters (the *test dimensions*, e.g. the number
of switches simulated by the SB generator, the number of simulated hosts, etc.).
In this way the user is able to express and execute multiple test cases into a
single run.

- **Scalable traffic generation**: NSTAT provides MT-Cbench, a multi-threaded
implementation of [Cbench](https://github.com/andi-bigswitch/oflops/tree/master/cbench),
aiming at emulating large-scale SDN topologies with thousands of switches and
bring controller performance to its limits.

- **Unification of stress tests**: NSTAT unifies existing and new test cases and
tools under a common environment. The tests currently implemented are:
    - *idle southbound scalability test*: boots up a topology at idle mode and
    counts installed switches and best installation times.
    - *active southbound scalability test*: sends OpenFlow traffic from a booted
    topology and measures controller performance as the topology scales.
    - *active southbound scalability test*: sends OpenFlow traffic from a booted
    topology for a large time window and measures controller performance in time.
    - *active northbound scalability test*: sends flow operations from the
    northbound interface of the controller and measures the time that it takes
    to the controller to perform these flow operations on the connected OpenFlow
    switches it controls.

- **Easy and rich configuration system**: NSTAT allows the user to easily
specify the test configuration parameters using a single JSON file. Nearly all
test components and procedures from component orchestration to plotting are
largely described by these configuration parameters.

- **Comprehensive reporting and flexible plotting system**: NSTAT provides
comprehensive output in a single HTML report, including all the information
required to fully describe a test. It is also supported by a flexible plot
generation methodology (within the configuration parameters JSON file) which
allows the user to easily specify plot types and parameters.

- **Modular and extensible architecture**: for most cases, NSTAT is not tightly
coupled to a specific controller or generator implementation or version. Rather,
it is pluggable to any controller/generator provided it adheres to certain
conventions. Furthermore, extending the existing test dimensions and result
statistics is rather easy and doesn't affect existing logic.

## Future releases features

See the [future releases](https://github.com/intracom-telecom-sdn/nstat/wiki/Future-releases) page


## Old releases features

See the [Release 1.0](https://github.com/intracom-telecom-sdn/nstat/wiki/Features-1-1) page

