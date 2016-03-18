## Release 1.3 (["Eunomia"](http://en.wikipedia.org/wiki/15_Eunomia)) features

- __Multinet based southBound idle stability tests__: in the current NSTAT release
this kind of tests are performed after utilizing the advantages offered by the
[multinet](https://github.com/intracom-telecom-sdn/multinet) tool. Therefore,
large scale topologies can be created in a fast and resource efficient way giving
NSTAT the ability to stress an SDN controller, in a much wider range in terms of
switch scalability.

- __Multinet based southBound active stability tests__: the current NSTAT release
supports initiating OpenFlow traffic transmission from Mininet switches to the
controller's southbound interface. Each switch initiates traffic by having one
of its attached hosts to generate traffic ([Mausezahn](http://www.perihel.at/sec/mz/mzguide.html), etc) towards another
attached host on the same switch. Controller is able to learn the switches
topology and forwards the packets along with their corresponding flows via the
L2swicth feature. In comparison to MT-Cbench active switches, NSTAT now performs
active stress tests with a more realistic OF switch implementation (OF 1.3) giving
the ability for more accurate results.

- __Traffic monitoring__: the current release of NSTAT allows for monitoring the
controller response throughput to the SouthBound devices connected to it. The
rationale is to be able to track the throughput at a given time while a stress
test still runs. This is achieved by sniffing the OF packets sent by the
controller to the switches using the
[oftraf](https://github.com/intracom-telecom-sdn/oftraf) tool which utilizes
external tools i.e `pcap` library etc.

## Core features

- **Fully automated, end-to-end testing**: NSTAT is responsible for automating
and sequencing every single step of the testing procedure, including:
    - *component lifecycle management* and *orchestration*: build, start,
      stop, etc., and synchronize the controller, emulator, NB apps
    - *test dimensioning*: iterate the test over a large space of experimental
      parameters
    - *online monitoring and sampling*: additional threads are being launched
      in the background to monitor component progress and collect performance
      results and runtime statistics
    - *reporting*: report generation and result plotting

 ![NSTAT features](images/nstat_1.2.png)

- **Exhaustive stress testing**: within a single run, NSTAT repeats the test
over an extensive experimental space defined by the cartesian product of all
*test dimensions*, e.g. the number of switches simulated by the SB emulator,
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
coupled to a specific controller or emulator implementation or version. Rather,
it is pluggable to any controller/emulator provided it adheres to certain
conventions. Furthermore, extending the existing test dimensions and result
statistics is rather easy and doesn't affect existing logic.

- **Multi-node test execution**: NSTAT allows the execution of its basic
components (controller, SouthBound emulator, NorthBound generator) on different
nodes. Every component can be built, started, executed and monitored on a node
(e.g. physical or virtual machine) specified in the configuration file, which is
assumed to be already up and running. NSTAT itself may run on a separate node
from which it orchestrates and monitors all other components. To make this
possible, nodes are assumed to support SSH connectivity and have already checked
out an identical instance of NSTAT source tree.


## Future releases features

See the [future releases](https://github.com/intracom-telecom-sdn/nstat/wiki/Future-releases) page

## Previous releases features

- [Release 1.2](https://github.com/intracom-telecom-sdn/nstat/wiki/Previous-Releases#release-12-eunomia-features)
- [Release 1.1](https://github.com/intracom-telecom-sdn/nstat/wiki/Previous-Releases#release-11-eunomia-features)
- [Release 1.0](https://github.com/intracom-telecom-sdn/nstat/wiki/Previous-Releases#release-10-eunomia-features)
