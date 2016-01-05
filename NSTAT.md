## Work flow

The general work flow of NSTAT is depicted below.

![NSTAT flow](images/nstat_flow.png)

The user provides a JSON input file with the configuration parameters
required by a test scenario. NSTAT parses these parameters, prepares and
initiates the test components (controller, generators), and repeats
the test for all different parameter combinations.
Each repetition produces a set of performance results and statistics
which are stored in an output JSON file.
At the end, NSTAT scans this file and produces a detailed report and
plots based on user configuration, all in a single HTML file.

## NSTAT stress tests

NSTAT currently supports the following stress test scenarios:

- `sb_idle_scalability_mininet`: __switch scalability__ test, with switches in
  __idle mode__ (not actively initiating traffic). Uses __Mininet__ to emulate
  switches in various topologies. The goal is to explore the maximum number of
  switches the controller can sustain, and how a certain-sized topology should
  be connected to the controller so that the latter can successfully discover
  it at the minimum time.
- `sb_idle_scalability_mtcbench`: __switch scalability__ test, with switches in
  __idle mode__. Uses __MT-Cbench__ to emulate switches.
- `sb_active_scalability_mtcbench`: __switch scalability__ test, with switches in
  __active mode__ (consistently initiating Packet-In events). Uses __MT-Cbench__ to
  emulate switches. The goal is to explore the maximum number of switches the
  controller can sustain, and how the controller throughput scales with the
  topology size.
- `sb_active_stability_mtcbench`: __controller stability__ test, with switches in
  __active mode__. Uses __MT-Cbench__ to emulate switches. The goal is to explore how
  controller throughput behaves in a large time window, with a fixed topology
  connected and sending traffic to it.
- `nb_active_scalability_mininet`: __flow scalability__ test, with NorthBound
  clients (apps) installing flows on the switches of a __Mininet__ topology. The
  goal is to discover the maximum number of flows the controller can handle from
  the NB interface, and how a given number of flows should be issued to the
  controller so that it can successfully install them on the switches

NSTAT provides fully automated controller and generator/emulator lifecycle
management. For this to be possible, it must be supplied with handling logic for
those components. The [code design](https://github.com/intracom-telecom-sdn/nstat/wiki/Code-design)
section describes the conventions that the handling logic of a component should
adhere to, in order for NSTAT to be able to execute tests with that component.
Currently NSTAT provides handling logic for the following components:
*  OpenDaylight Helium SR3 controller
*  OpenDaylight Lithium SR1 controller
*  OpenDaylight Lithium SR2 controller
*  MT-Cbench traffic generator
*  [Custom topologies with Mininet](https://github.com/intracom-telecom-sdn/nstat/wiki/Mininet-custom-topologies) emulator


## Usage

```bash
$ python ./test_orchestrator --help
usage: test_orchestrator.py [-h] --test TEST_TYPE [--bypass-execution]
                            --ctrl-base-dir CTRL_BASE_DIR --gen-base-dir
                            GEN_BASE_DIR --json-config JSON_CONFIG
                            --json-output JSON_OUTPUT --html-report
                            HTML_REPORT [--log-file LOG_FILE] --output-dir
                            OUTPUT_DIR

  -h, --help            show this help message and exit
  --test TEST_TYPE      Test type:
                                  {sb_active_scalability_mtcbench,
                                  sb_active_stability_mtcbench,
                                  sb_idle_scalability_mtcbench,
                                  sb_idle_scalability_mininet,
                                  nb_active_scalability_mininet}
  --bypass-execution    Bypass test execution and proceed to report
                        generation, based on a previous output.
  --ctrl-base-dir CTRL_BASE_DIR
                        Controller base directory
  --sb-generator-base-dir SB_GEN_BASE_DIR
                        MT-Cbench or Mininet generator base directory
  --nb-generator-base-dir SB_GEN_BASE_DIR
                        Northbound traffic generator base directory
  --json-config JSON_CONFIG
                        Test configuration file (JSON)
  --json-output JSON_OUTPUT
                        Output JSON file
  --html-report HTML_REPORT
                        Generated HTML report file
  --log-file LOG_FILE   File to keep test logs
  --output-dir OUTPUT_DIR
                        Output directory to store produced files
  --logging-level LOGGING_LEVEL
                        Setting the level of the logging messages.Can have one of the following values:
                        INFO
                        DEBUG (default)
                        ERROR
```

The command-line options for NSTAT are:

- `--test` can be set to any of the supported test scenarios described above (`sb_active_scalability_mtcbench`, `sb_active_stability_mtcbench`, `sb_idle_scalability_mtcbench`, `sb_idle_scalability_mininet`, `nb_active_scalability_mininet`)
- `--bypass-execution` (optional) if this option is specified, the test
  execution stage from NSTAT work-flow will be bypassed and a previously
  generated JSON output will be used to produce the `*.html` report.
- `--ctrl-base-dir` specifies the controller base directory, i.e. the
  directory containing the controller handlers.
- `--sb-generator-base-dir` specifies the southbound generator base directory,
i.e. the directory containing southbound generator handlers (MT-Cbench, Mininet
etc.)
- `--nb-generator-base-dir` specifies the northbound generator base directory,
i.e. the directory containing northbound generator handlers.
- `--json-config` specifies the name of the JSON file containing the test
configuration parameters.
- `--json-output` specifies the name of the JSON output file produced after
  test execution.
- `--html-report` specifies the name of the HTML report produced after result
  analysis.
- `--log-file` (optional) specifies the name of the log file used to capture all
  output from  the test. If this option is not specified all output
  will be printed in the console.
- `--output-dir` specifies the name of the directory where all produced files
  (JSON output, plots, HTML report, controller logs) are stored at the
  end.


## Configuration keys

A test is described end-to-end --from controller/generator management to report
generation-- with an input JSON file that contains the test **configuration keys**.

The configuration keys are test parameters that describe almost every aspect of
test execution, e.g. handling logic, execution environment parameters, test
parameters, etc.

The configuration keys for each test scenario are described in detail at the
corresponding wiki pages.

Of particular importance are the array-valued configuration keys, i.e. those
encoded as JSON arrays. These define the **test dimensions** in a test scenario.
Essentially, a test dimension affects the output of a stress test and that is
why NSTAT repeats the test for every value of the array.
We are used to say that the test dimensions determine the **experimental space**
of a test scenario.


## Result keys

The results produced by NSTAT are stored in a JSON output file and organized
as an **array of result objects** (or **samples**). A result object is a set
of **result key-value pairs**, i.e. a set of key-value pairs that fully
describe the results of a test iteration.
These values typically include:
- the values of the test dimensions for this test iteration,
- the actual performance results,
- secondary runtime statistics,
- other test configuration parameters

Again, the result keys for each test scenario are described at the corresponding
wiki pages.

To produce customized plots on the results, refer to the
[plotting](https://github.com/intracom-telecom-sdn/nstat/wiki/plotting) page
for detailed info.


### Multinode test execution

In this release of NSTAT, distributed execution support is added. At this
point in the release 1.2 the deployment of nodes, on which NSTAT will run,
must be made manually. We have distinguish five different node types.

1. **node_nstat**: the node where the orchestration logic of NSTAT will be
   executed and where results, reports and logs are gathered.
2. **node_controller**: the node where the controller will run
3. **node_cbench**: the node where
   [MT-Cbench traffic generator](https://github.com/intracom-telecom-sdn/mtcbench)
   will run
4. **node_mininet**: the node where
   [Mininet topology generator](https://github.com/intracom-telecom-sdn/nstat/wiki/Mininet-custom-topologies)
   will run
5. **node_nb_generator**: the node where
   [Northbound traffic generator](https://github.com/intracom-telecom-sdn/nstat/wiki/Controller-northbound-generator)
   will run

We must also have the following conventions on every node mentioned above
* NSTAT code must be cloned under the same path
* all the nodes must have an SSH server running and a user with the ability to
  open SSH connections, using its credentials and run root privileged commands
  passwordless
* all nodes will be interconnected.

In future releases
[Automated node management and orchestration](https://github.com/intracom-telecom-sdn/nstat/wiki/Future-releases)
will be implemented and all the some of the above conventions will be
automatically orchestrated.

The implementation of NSTAT gives flexibility on the execution scheme that
someone will decide to follow. For example, according to the configuration
(see stress test pages),NSTAT could monolithically run on a single node,
or controller could run separately on a dedicated node and all the rest
components (MT-Cbench traffic generator, mininet topology generator,
Northbound traffic generator) on another one.

For a quick deployment of NSTAT nodes on Virtualbox VMs,
[vagrant](https://www.vagrantup.com/) scripts are provided for each of the
mentioned nodes. Also the provisioning script in folder
[vagrant/base/provisioning](https://github.com/intracom-telecom-sdn/nstat/tree/master/vagrant/base/provisioning)
 could be used for custom nodes implementation. More details about how to use
 these scripts, can be found in the
 [installation](https://github.com/intracom-telecom-sdn/nstat/wiki/Installation)
 page.


### Configuration keys relevant to Multinode execution

NSTAT must be able to initiate SSH connections on nodes that were mentioned on
the previous section. For that reason some configuration keys are necessary
and they are common on all test configuration files.

| Config key                          | type                     | description                                      |
|:------------------------------------|:-------------------------|:--------------------------------------------------|
| `nstat_node_spec`                   | string                   | Vagrant provisioning script for NSTAT VM |
| `nstat_host_ip`                     | string                   | IP Address of the Host machine where the NSTAT VM will be created |
| `nstat_node_ip`                     | string                   | IP Address of the NSTAT VM |
| `nstat_node_ssh_port`               | string                   | the ssh port of the NSTAT VM |
| `nstat_node_username`               | string                   | username for ssh login in the NSTAT VM |
| `nstat_node_password`               | string                   | password for ssh login in the NSTAT VM |
| `controller_node_spec`              | string                   | Vagrant provisioning script for Controller VM |
| `controller_host_ip`                | string                   | IP Address of the Host machine where the Controller VM will be created |
| `controller_node_ip`                | string                   | IP Address of the Controller VM |
| `controller_node_ssh_port`          | string                   | The ssh port of the Controller VM |
| `controller_node_username`          | string                   | Username for ssh login in the Controller VM |
| `controller_node_password`          | string                   | Password for ssh login in the Controller VM |
| `cbench_node_spec`                  | string                   | Vagrant provisioning script for Mininet VM |
| `cbench_host_ip`                    | string                   | IP Address of the Host machine where the MT-Cbench VM will be created |
| `cbench_node_ip`                    | string                   | IP Address of the MT-Cbench VM |
| `cbench_node_ssh_port`              | string                   | The ssh port of the MT-Cbench VM |
| `cbench_node_username`              | string                   | username for ssh login in the MT-Cbench VM |
| `cbench_node_password`              | string                   | password for ssh login in the MT-Cbench VM |
| `mininet_node_spec`                 | string                   | Vagrant provisioning script for Mininet VM |
| `mininet_host_ip`                   | string                   | IP Address of the Host machine where the Mininet VM will be created |
| `mininet_node_ip`                   | string                   | IP Address of the Mininet VM |
| `mininet_node_ssh_port`             | string                   | The ssh port of the Mininet VM |
| `mininet_node_username`             | string                   | username for ssh login in the Mininet VM |
| `mininet_node_password`             | string                   | password for ssh login in the Mininet VM |
| `nb_generator_node_spec`            | string                   | Vagrant provisioning script for Northbound traffic generator VM |
| `nb_generator_run_handler`          | string                   | executable for starting Northbound traffic generator (relative to `--nb-generator-base-dir` command line parameter) |
| `nb_generator_host_ip`              | string                   | IP Address of the Host machine where the Northbound traffic generator VM will be created |
| `nb_generator_node_ip`              | string                   | IP Address of the Northbound traffic generator VM |
| `nb_generator_node_ssh_port`        | string                   | the ssh port of the Northbound traffic generator VM |
| `nb_generator_node_username`        | string                   | username for ssh login in the Northbound traffic generator VM |
| `nb_generator_node_password`        | string                   | password for ssh login in the Northbound traffic generator VM |
