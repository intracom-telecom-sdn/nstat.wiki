# NSTAT features

## Release 1.2 (["Eunomia"](http://en.wikipedia.org/wiki/15_Eunomia)) features

- **[NEW] Multi-node test execution**: the current release of NSTAT makes
available for its basic components i.e controller, southbound generator and
northbound generator, to be started, executed, orchestrated and monitored on
different nodes. In this context, nodes are VMs that have been already launched,
have established connectivity with each other and an identical workspace. NSTAT
runs on a central node (i.e NSTAT node) from which it starts orchestrates and
monitors the components on all other nodes, reporting finally the test results
after a specific stress test is over.
- **[NEW] Northbound generator handlers**: in the current release, northbound
traffic generation logic has been decoupled from the northbound NSTAT tests.
Separate northbound handlers have been implemented able to be executed from a
separate node (northbound generator node). Therefore, northbound generation logic
can run on a separate node as it happens with every other NSTAT component
(see southbound traffic generation).


- Custom Mininet topologies**: NSTAT provides
logic for [configurable boot-up and management of well-known Mininet topologies](https://github.com/intracom-telecom-sdn/nstat/wiki/Mininet-custom-topologies)
(disconnected, linear, mesh). This handling logic can be used in all stress test
scenarios involving Mininet.

- Flow scalability stress test**: a new test scenario has been implemented
for flow scalability. In this case, a configurable number of NorthBound
clients (apps) install flows on the switches of a Mininet topology and at a
configurable rate. Further details can be found at
[Northbound active scalability tests](https://github.com/intracom-telecom-sdn/nstat/wiki/Flow-scalability-test-with-idle-Mininet-switches).

- Vagrant setup environment**: a Vagrantfile along with provisioning scripts
 are provided as a means to offer an easy to configure, reproducible and
portable build- and runtime environment for NSTAT.

- **Fully automated, end-to-end testing**: NSTAT is responsible for automating
and sequencing every single step of the testing procedure, including:
    - *component lifecycle management* and *orchestration*: build, start,
      stop, etc., and synchronize the controller, generator, NB apps
    - *test dimensioning*: iterate the test over a large space of experimental
      parameters
    - *online monitoring and sampling*: additional threads are being launched
      in the background to monitor component progress and collect performance
      results and runtime statistics
    - *reporting*: report generation and result plotting

 ![NSTAT features](images/nstat_architecture.png)

- **Exhaustive stress testing**: within a single run, NSTAT repeats the test
over an extensive experimental space defined by the cartesian product of all
*test dimensions*, e.g. the number of switches simulated by the SB generator,
the number of simulated hosts, etc.. This allows the user to express and execute
multiple test iterations into a single run, and to easily discover controller
behavior at extreme cases.

- **Scalable traffic generation**: NSTAT provides MT-Cbench, a multi-threaded
implementation of [Cbench](https://github.com/andi-bigswitch/oflops/tree/master/cbench),
aiming at emulating large-scale SDN topologies with thousands of switches and
bring controller performance to its limits.

- **Unification of stress tests**: NSTAT unifies existing and new test cases and
tools under a common environment. A summary of the supported tests is given
[here](https://github.com/intracom-telecom-sdn/nstat/wiki/NSTAT)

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


## Previous releases features

See the [Release 1.1](https://github.com/intracom-telecom-sdn/nstat/wiki/Previous-Releases) page

See the [Release 1.0](https://github.com/intracom-telecom-sdn/nstat/wiki/Previous-Releases) page
