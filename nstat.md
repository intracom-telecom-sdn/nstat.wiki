<style>
.markdown-body img {
    max-width: 800px;
    box-sizing: border-box;
    width: 100%;
    height: auto;
}
</style>

# NSTAT

## Work flow

The general work flow of NSTAT is depicted in the figure below.

NSTAT flow                           |
:-----------------------------------:|
![NSTAT flow](images/nstat_flow.png) |

The user provides a JSON input file containing all the required test
configuration parameters. NSTAT parses the parameters, prepares and
initiates the test components (controller, generator), and executes
the test for all different values of test parameters specified.
From each such iteration a set of performance results and statistics
is produced, and all such sets are stored in an output JSON file.
Subsequently, NSTAT scans the results the produces detailed report and
plots based on user configuration, which are all stored in a single
HTML file.

## NSTAT stress tests

NSTAT currently supports the following array of tests:

| Test Name      | Test Description|
| :------------- | :---------------|
| sb_active_scalability_cbench     | southbound test running Cbench to produce traffic       |
| sb_active_stability_cbench       | southbound test running Cbench to produce traffic for large amounts of time to test stability      |
| sb_active_scalability_mtcbench   | southbound test running MT-Cbench to produce traffic       |
| sb_active_stability_mtcbench     | southbound test running MT-Cbench to produce traffic for large amounts of time to test stability      |
| sb_idle_scalability_cbench       | southbound test running Cbench without producing traffic to test how many idle switches the controller can handle       |
| sb_idle_stability_cbench         | southbound test running Cbench without producing traffic to test how many idle switches the controller can handle. The test runs  for large amounts of time to test stability      |
| sb_idle_scalability_mtcbench     | southbound test running MT-Cbench without producing traffic to test how many idle switches the controller can handle.|
| sb_idle_stability_mtcbench       | southbound test running MT-Cbench without producing traffic to test how many idle switches the controller can handle. The test runs  for large amounts of time to test stability      |
| sb_idle_scalability_mininet      | southbound test with a VM running Mininet without producing traffic to test how many idle switches the controller can handle.|
| nb_active_scalability_mininet    | northbound test with a VM running Mininet that installs flows into the controller's DataStore.|

It also supports fully automated controller and
generator lifecycle management. For this to be possible, it must be supplied
with handling logic for those components. The [code design](https://github.com/intracom-telecom-sdn/nstat/wiki/Code-design) section
describes the conventions that the handling logic of a controller or generator
should adhere to, in order NSTAT to be able to execute tests with that
controller/generator. Currently NSTAT provides handling logic for [OpenDaylight
Helium SR3,OpenDaylight Lithium](https://github.com/intracom-telecom-sdn/nstat/wiki/Code-design#opendaylight-helium-sr3-handlers) controller, and [Cbench/MT-Cbench](https://github.com/intracom-telecom-sdn/nstat/wiki/Code-design#code-structure) and [Mininet](put mininet here) generators.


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

```

The command-line options of NSTAT are:

- `--test` can be set to any of the supported test cases described above.
- `--ctrl-base-dir` specifies the controller base directory, i.e. the
  directory containing controller handlers
- `--sb-generator-base-dir` specifies the southbound generator base directory,
i.e. the directory containing generator handlers (cbench, Mininet etc.)
- `--json-config` specifies the name of the JSON file containing the test
configuration parameters
- `--json-output` specifies the name of the JSON output file produced after
  test execution
- `--html-report` specifies the name of the HTML report produced after result
  analysis
- `--output-dir` specifies the name of the directory where all produced files
  (JSON output, plots, HTML report, controller logs) are stored at the
  end
- `--log-file` (optional) specifies the name of the log file used to hold all
  output from  the test. If this option is not specified all output
  will be printed in the console
- `--bypass-execution` (optional) if this option is specified, the test
  execution stage from NSTAT work-flow will be bypassed and a previously
  generated JSON output will be used to produce the report


## Configuration keys

A test is described end-to-end -from controller/generator management to report
generation with an input JSON file that contains the test **configuration keys**.
The configuration keys are test parameters that describe almost every aspect of
test execution, e.g. handling logic, execution environment parameters, test
parameters, etc..

Most configuration keys are common for both active and idle tests, while
certain are test-specific. These are listed in the following sections.

Of particular importance are the configuration keys encoded as JSON arrays.
These keys define the **test iterable parameters**, or the **test dimensions**,
which means that the test will be repeated for every possible combination of
their specified values. We are used to say that these dimensions determine the
**test experimental space**.

## Result keys
Same as configuration tests

### Plot configuration

See the [plotting](https://github.com/intracom-telecom-sdn/nstat/wiki/plotting) page.


## Result keys

The results produced by NSTAT are stored in a JSON output file and organized
as an **array of result objects** (or **samples**). A result object is a set
of **result key-value pairs**, i.e. a set of key-value pairs that fully
describe the results of a test iteration.
These values include:
- the values of the test dimensions for this test iteration
- the actual performance results
- secondary runtime statistics
- other test configuration parameters that are common for all iterations

The result objects produced by active and idle tests contain the result
keys mentioned below.



