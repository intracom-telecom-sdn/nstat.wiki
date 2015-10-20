# NSTAT

## Work flow

The general work flow of NSTAT is depicted in the figure below.

![NSTAT flow](images/nstat_flow.png)

The user provides a JSON input file containing all the required test
configuration parameters. NSTAT parses the parameters, prepares and
initiates the test components (controller, generator), and executes
the test for all different values of test parameters specified.
From each such iteration a set of performance results and statistics
is produced, and all such sets are stored in an output JSON file.
Subsequently, NSTAT scans the results and produces a detailed report and
plots based on the user configuration, which are all stored in a single
HTML file.

## NSTAT stress tests

NSTAT currently supports the following stress test scenarios:

- **sb_idle_scalability_mininet**: *switch scalability* test, with switches in
  *idle mode* (not actively initiating traffic). Uses Mininet to emulate switches in
  various topologies. The goal is to explore the maximum number of switches the
  controller can sustain, and how a certain-sized topology should be connected
  to the controller so that the latter can successfully discover it at the
  minimum time.
- **sb_idle_scalability_cbench**: switch scalability test, with switches in idle
  mode. Uses Cbench to emulate switches.
- **sb_idle_scalability_mtcbench**: switch scalability test, with switches in idle
  mode. Uses MT-Cbench to emulate switches.
- **sb_active_scalability_cbench**: switch scalability test, with switches in
  *active mode* (consistently initiating Packet-In events). Uses Cbench to emulate
  switches. The goal is to explore the maximum number of switches the controller
  can sustain, and how the controller throughput scales with the topology size.
- **sb_active_scalability_mtcbench**: switch scalability test, with switches in
  active mode. Uses MT-Cbench to emulate switches.
- **sb_active_stability_cbench**: controller stability test, with switches in
  active mode. Uses Cbench to emulate switches. The goal is to explore how
  controller throughput behaves in a large time window, with a fixed topology
  connected and sending traffic to it.
- **sb_active_stability_mtcbench**: controller stability test, with switches in
  active mode. Uses MT-Cbench to emulate switches.
- **nb_active_scalability_mininet**: *flow scalability* test, with NorthBound
  clients (apps) installing flows on the switches of a Mininet topology. The
  goal is to discover the maximum number of flows the controller can handle from
  the NB interface, and how a given number of flows should be issued to the
  controller so that it can successfully install them on the switches

NSTAT provides fully automated controller and generator/emulator lifecycle
management. For this to be possible, it must be supplied with handling logic for
those components. The [code design](https://github.com/intracom-telecom-sdn/nstat/wiki/Code-design)
section describes the conventions that the handling logic of a component should
adhere to, in order for NSTAT to be able to execute tests with that component.
Currently NSTAT provides handling logic for the following components:
*  [OpenDaylight Helium SR3](https://github.com/intracom-telecom-sdn/nstat/wiki/Code-design#opendaylight-lithium-sr1helium-sr3-handlers)
   controller
*  [OpenDaylight Lithium](https://github.com/intracom-telecom-sdn/nstat/wiki/Code-design#opendaylight-lithium-sr1helium-sr3-handlers)
controller
*  [Cbench/MT-Cbench](https://github.com/intracom-telecom-sdn/nstat/wiki/Code-design#code-structure)
   generators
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
                                  {sb_active_scalability_cbench,
                                  sb_active_scalability_mtcbench,
                                  sb_active_stability_cbench,
                                  sb_active_stability_mtcbench,
                                  sb_idle_scalability_cbench,
                                  sb_idle_scalability_mtcbench,
                                  sb_idle_scalability_mininet,
                                  nb_active_scalability_mininet}
  --bypass-execution    Bypass test execution and proceed to report
                        generation, based on a previous output.
  --ctrl-base-dir CTRL_BASE_DIR
                        Controller base directory
  --sb-generator-base-dir SB_GEN_BASE_DIR
                        Cbench or Mininet generator base directory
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

- `--test` can be set to any of the supported test cases described above.
- `--ctrl-base-dir` specifies the controller base directory, i.e. the
  directory containing the controller handlers.
- `--sb-generator-base-dir` specifies the southbound generator base directory,
i.e. the directory containing generator handlers (Cbench, Mininet etc.)
- `--json-config` specifies the name of the JSON file containing the test
configuration parameters.
- `--json-output` specifies the name of the JSON output file produced after
  test execution.
- `--html-report` specifies the name of the HTML report produced after result
  analysis.
- `--output-dir` specifies the name of the directory where all produced files
  (JSON output, plots, HTML report, controller logs) are stored at the
  end.
- `--log-file` (optional) specifies the name of the log file used to capture all
  output from  the test. If this option is not specified all output
  will be printed in the console.
- `--bypass-execution` (optional) if this option is specified, the test
  execution stage from NSTAT work-flow will be bypassed and a previously
  generated JSON output will be used to produce the `*.html` report.


## Configuration keys

A test is described end-to-end, from controller/generator management to report
generation, with an input JSON file that contains the test **configuration keys**.
The configuration keys are test parameters that describe almost every aspect of
test execution, e.g. handling logic, execution environment parameters, test
parameters, etc.

The configuration keys for each test scenario are described at the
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

Again, the result keys for each test scenario are described at the
corresponding wiki pages.

To produce customized plots on the results, refer to the
[plotting](https://github.com/intracom-telecom-sdn/nstat/wiki/plotting) page
for detailed info.
