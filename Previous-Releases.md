# Previous releases

## Release 1.2 (["Eunomia"](http://en.wikipedia.org/wiki/15_Eunomia)) features


- Multi-node test execution: NSTAT allows the execution of its basic components
(controller, SouthBound emulator, NorthBound generator) on different nodes.
Every component can be built, started, executed and monitored on a node (e.g.
physical or virtual machine) specified in the configuration file, which is
assumed to be already up and running. NSTAT itself may run on a separate node
from which it orchestrates and monitors all other components. To make this
possible, nodes are assumed to support SSH connectivity and have already checked
out an identical instance of NSTAT source tree.

- NorthBound flow generation handlers: NorthBound traffic generation logic is
decoupled from the flow scalability test. Separate NorthBound handlers are
supported and can be executed from a separate node ("NorthBound generator node"),
as it happens with every other NSTAT component.



## Release 1.1 (["Eunomia"](http://en.wikipedia.org/wiki/15_Eunomia)) features

- Custom Mininet topologies**: NSTAT provides
logic for [configurable boot-up and management of well-known Mininet topologies](https://github.com/intracom-telecom-sdn/nstat/wiki/Mininet-custom-topologies)
(disconnected, linear, mesh). This handling logic can be used in all stress test
scenarios involving Mininet. (removed from after Release 1.3. Switch scalability
tests using Mininet have been replaced by the deployment of the
[Multinet](https://github.com/intracom-telecom-sdn/multinet) emulator)

- Flow scalability stress test**: a new test scenario has been implemented
for flow scalability. In this case, a configurable number of NorthBound
clients (apps) install flows on the switches of a Mininet topology and at a
configurable rate. Further details can be found at
[Northbound active scalability tests](https://github.com/intracom-telecom-sdn/nstat/wiki/Flow-scalability-test-with-idle-Multinet-switches).

- Vagrant setup environment**: a Vagrantfile along with provisioning scripts
 are provided as a means to offer an easy to configure, reproducible and
portable build- and runtime environment for NSTAT.


## Release 1.0 (["Eunomia"](http://en.wikipedia.org/wiki/15_Eunomia)) features

- **Fully automated, end-to-end testing**: The key components in NSTAT tests
are the SDN controller and the southbound OpenFlow traffic generator. NSTAT is
responsible for automating and sequencing every single step of the testing
procedure, including:
    - *component lifecycle management* and *orchestration*: build, start,
      stop, etc., and synchronize the controller and generator,
    - *test dimensioning*: iterate the test over a large space of experimental
      parameters,
    - *online monitoring and sampling*: additional threads are being launched
      in the background to monitor component progress and collect performance
      results and runtime statistics,
    - *reporting*: report generation and result plotting

![NSTAT features](images/nstat_architecture.png)


- **Exhaustive stress testing**: within a single run, NSTAT repeats the test
over an extensive experimental space defined by the cartesian product of all
iterable test configuration parameters (the *test dimensions*, e.g. the number
of switches simulated by the SB emulator, the number of simulated hosts, etc.).
In this way the user is able to express and execute multiple test cases into a
single run.

- **Scalable traffic generation**: NSTAT provides MT-Cbench, a multi-threaded
implementation of [Cbench](https://github.com/andi-bigswitch/oflops/tree/master/cbench),
aiming at emulating large-scale SDN topologies with thousands of switches and
bring controller performance to its limits.

- **Unification of stress tests**: NSTAT unifies existing and new test cases and
tools under a common environment. The tests currently implemented are:
    - *idle southbound scalability test*: boots up a topology at idle mode and
    counts installed switches and best installation times
    - *active southbound scalability test*: sends OpenFlow traffic from a booted
    topology and measures controller performance as the topology scales
    - *active southbound scalability test*: sends OpenFlow traffic from a booted
    topology for a large time window and measures controller performance in time
    - *active northbound scalability test*: sends flow operations from the
    northbound interface of the controller and measures the time that it takes
    to the controller to perform these flow operations on the connected OpenFlow
    switches it controls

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
coupled to a specific controller or emulator implementation or version. Rather,
it is pluggable to any controller/emulator provided it adheres to certain
conventions. Furthermore, extending the existing test dimensions and result
statistics is rather easy and doesn't affect existing logic.
