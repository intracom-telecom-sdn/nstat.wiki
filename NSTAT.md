## Work flow

The general work flow of NSTAT is depicted below.

![NSTAT flow](images/nstat_flow.png)

The user provides a JSON input file with the configuration parameters
required by a test scenario. NSTAT parses these parameters, prepares and
initiates the test components (controller, network emulators), and repeats
the test for all different parameter combinations.
Each repetition produces a set of performance results and statistics
which are stored in an output JSON file.
At the end, NSTAT scans this file and produces a detailed report and
plots based on user configuration, all in a single HTML file.

## NSTAT stress tests

NSTAT currently supports the following stress test scenarios:

- [sb_active_scalability_mtcbench](https://github.com/intracom-telecom-sdn/nstat/wiki/Switch-scalability-test-with-active-MT-Cbench-switches):
__switch scalability__ test, with switches in
  __active mode__ (consistently initiating Packet-In events).
  - goal: Explore the maximum number of switches the
  controller can sustain, and how the controller throughput scales with the
  topology size.
  - network emulator: [MT-Cbench](https://github.com/intracom-telecom-sdn/mtcbench)
- [sb_active_scalability_multinet](https://github.com/intracom-telecom-sdn/nstat/wiki/Switch-scalability-test-with-active-Multinet-switches):
__switch scalability__ test, with switches in __active mode__ (consistently
initiating Packet-In events).
  - goal: explore the maximum number of switches the controller can sustain, and how
the controller throughput scales with the topology size while traffic is
present between the controller and switches.
  - network emulator: [Multinet](https://github.com/intracom-telecom-sdn/multinet)
(in order to achieve large scale topologies).
- [sb_idle_scalability_multinet](https://github.com/intracom-telecom-sdn/nstat/wiki/Switch-scalability-test-with-idle-Multinet-switches):
__switch scalability__ test, with switches in __idle mode__ (not actively initiating traffic).
  - goal: explore the maximum number of switches the controller can sustain, and how
  a certain-sized topology should be connected to the controller so that the
  latter can successfully discover it at the minimum time.
  - network emulator: [Multinet](https://github.com/intracom-telecom-sdn/multinet)
- [sb_idle_scalability_mtcbench](https://github.com/intracom-telecom-sdn/nstat/wiki/Switch-scalability-test-with-idle-MT-Cbench-switches):
__switch scalability__ test, with switches in __idle mode__.
  - goal: same as for the `sb_idle_scalability_multinet` stress test, however
  switches are of OF1.0 and no other topology alternative is available apart from
  disconnected.
  - network emulator: [MT-Cbench](https://github.com/intracom-telecom-sdn/mtcbench)
- [sb_active_stability_mtcbench](https://github.com/intracom-telecom-sdn/nstat/wiki/Controller-stability-test-with-active-MT-Cbench-switches):
 __controller stability__ test, with switches in  __active mode__.
  - goal: explore how  controller throughput behaves in a large time window,
  with a fixed topology connected and sending traffic to it.
  - network emulator: [MT-Cbench](https://github.com/intracom-telecom-sdn/mtcbench)
- [sb_idle_stability_multinet](https://github.com/intracom-telecom-sdn/nstat/wiki/Controller-stability-test-with-idle-Multinet-switches):
__controller stability__ test, with switches in
  __idle mode__.
  - goal: explore how  controller throughput behaves in a large time window,
  with a fixed topology connected while no traffic is present.
  - network emulator: [Multinet](https://github.com/intracom-telecom-sdn/multinet)
- [nb_active_scalability_multinet](https://github.com/intracom-telecom-sdn/nstat/wiki/Flow-scalability-test-with-idle-Multinet-switches):
__flow scalability__ test, with NorthBound clients (apps) installing flows on the switches of a __Multinet__ topology.
  - goal: discover the maximum number of flows the controller can handle from
  the NB interface, and how a given number of flows should be issued to the
  controller so that it can successfully install them on the switches
  - network emulator: [Multinet](https://github.com/intracom-telecom-sdn/multinet)

NSTAT provides fully automated controller and generator/emulator lifecycle
management. For this to be possible, it must be supplied with handling logic for
those components. The [code design](https://github.com/intracom-telecom-sdn/nstat/wiki/Code-design)
section describes the conventions that the handling logic of a component should
adhere to, in order for NSTAT to be able to execute tests with that component.
Currently NSTAT provides handling logic for the following components:
*  [OpenDaylight Beryllium](https://nexus.opendaylight.org/content/groups/public/org/opendaylight/integration/distribution-karaf/0.4.0-Beryllium/distribution-karaf-0.4.0-Beryllium.zip) controller
*  [OpenDaylight Beryllium RC2](https://nexus.opendaylight.org/content/repositories/autorelease-1058/org/opendaylight/integration/distribution-karaf/0.4.0-Beryllium-RC2/distribution-karaf-0.4.0-Beryllium-RC2.zip) controller
*  [OpenDaylight Lithium SR3](https://nexus.opendaylight.org/content/groups/public/org/opendaylight/integration/distribution-karaf/0.3.3-Lithium-SR3/distribution-karaf-0.3.3-Lithium-SR3.zip) controller
*  [OpenDaylight Lithium SR2](https://nexus.opendaylight.org/content/groups/public/org/opendaylight/integration/distribution-karaf/0.3.2-Lithium-SR2/distribution-karaf-0.3.2-Lithium-SR2.zip) controller
*  [OpenDaylight Lithium SR1](https://nexus.opendaylight.org/content/groups/public/org/opendaylight/integration/distribution-karaf/0.3.1-Lithium-SR1/distribution-karaf-0.3.1-Lithium-SR1.zip) controller
*  [OpenDaylight Helium SR3](https://nexus.opendaylight.org/content/groups/public/org/opendaylight/integration/distribution-karaf/0.2.3-Helium-SR3/distribution-karaf-0.2.3-Helium-SR3.zip) controller
*  [MT-Cbench](https://github.com/intracom-telecom-sdn/mtcbench) emulator
*  [Multinet](https://github.com/intracom-telecom-sdn/multinet) emulator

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
                                  sb_active_scalability_multinet,
                                  sb_idle_scalability_mtcbench,
                                  sb_idle_scalability_multinet,
                                  sb_idle_stability_multinet,
                                  nb_active_scalability_multinet}
  --bypass-execution    bypass test execution and proceed to report
                        generation, based on a previous output.
  --ctrl-base-dir CTRL_BASE_DIR
                        controller base directory
  --sb-generator-base-dir SB_GEN_BASE_DIR
                        southbound traffic generator base directory,
                        supported generators: MT-Cbench, Mininet or Multinet
  --nb-generator-base-dir SB_GEN_BASE_DIR
                        northbound traffic generator base directory
  --json-config JSON_CONFIG
                        json test input (configuration) file name
  --json-output JSON_OUTPUT
                        json test output (results) file name
  --html-report HTML_REPORT
                        html report file name
  --log-file LOG_FILE   log file name
  --output-dir OUTPUT_DIR
                        result files output directory
  --logging-level LOGGING_LEVEL
                        log level set. Possible values are:
                        INFO
                        DEBUG (default)
                        ERROR
```

The command-line options for NSTAT are:

- `--test` can be set to any of the supported test scenarios described above (sb_active_scalability_mtcbench,
                                  sb_active_stability_mtcbench, sb_active_scalability_multinet,
                                  sb_idle_scalability_mtcbench, sb_idle_scalability_multinet,
                                  sb_idle_stability_multinet, nb_active_scalability_multinet)
- `--bypass-execution` (optional) if this option is specified, the test
  execution stage from NSTAT work-flow will be bypassed and a previously
  generated JSON output will be used to produce the `*.html` report.
- `--ctrl-base-dir` specifies the controller base directory, i.e. the
  directory containing the controller handlers.
- `--sb-generator-base-dir` specifies the southbound generator base directory,
i.e. the directory containing southbound emulator handlers (MT-Cbench, Multinet
etc.)
- `--nb-generator-base-dir` specifies the northbound generator base directory,
i.e. the directory containing northbound emulator handlers.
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
-  `--logging-level` specifies the NSTAT logging level during test execution.
Three different logging levels are supported. INFO, DEBUG (default), ERROR.


## Configuration keys

A test is described end-to-end --from controller/emulator management to report
generation with an input JSON file that contains the test
**configuration keys**.

The configuration keys are test parameters that describe every aspect of
test execution, e.g. handling logic, execution environment parameters, test
parameters, remote nodes deployment parameters etc.

The configuration keys for each test scenario are described in detail at the
corresponding wiki pages.

Of particular importance are the array-valued configuration keys, i.e. those
encoded as JSON arrays. These define the **test dimensions** in a test scenario.
Essentially, a test dimension affects the output of a stress test and that is
why NSTAT repeats the test for every value of the array. We are used to saying
that the test dimensions determine the **experimental space** of a test scenario.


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

