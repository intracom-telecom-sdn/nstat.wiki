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
Subsequently, NSTAT scans the results the produces detailed report and 
plots based on user configuration, which are all stored in a single 
HTML file. 

NSTAT currently supports two kinds of test, [southbound active test](https://github.com/intracom-telecom-sdn/nstat/wiki/SB-Active-Test) and
[southbound idle test](https://github.com/intracom-telecom-sdn/nstat/wiki/SB-Idle-Test). It also supports fully automated controller and
generator lifecycle management. For this to be possible, it must be supplied
with handling logic for those components. The [code design](https://github.com/intracom-telecom-sdn/nstat/wiki/Code-design) section
describes the conventions that the handling logic of a controller or generator
should adhere to, in order NSTAT to be able to execute tests with that
controller/generator. Currently NSTAT provides handling logic for [OpenDaylight
Helium SR3](https://github.com/intracom-telecom-sdn/nstat/wiki/Code-design#opendaylight-helium-sr3-handlers) controller, and [Cbench/MT-Cbench](https://github.com/intracom-telecom-sdn/nstat/wiki/Code-design#code-structure) generators. 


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
  --test TEST_TYPE      Test type: {active,idle}
  --bypass-execution    Bypass test execution and proceed to report
                        generation, based on a previous output.
  --ctrl-base-dir CTRL_BASE_DIR
                        Controller base directory
  --gen-base-dir GEN_BASE_DIR
                        Generator base directory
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

- `--test` can be set to either `"active"` or `"idle"`, instructing NSTAT to 
  execute a [southbound active test](https://github.com/intracom-telecom-sdn/nstat/wiki/SB-Active-Test) or a [southbound idle test](https://github.com/intracom-telecom-sdn/nstat/wiki/SB-Idle-Test),
  respectively 
- `--ctrl-base-dir` specifies the controller base directory, i.e. the 
  directory containing controller handlers
- `--gen-base-dir` specifies the generator base directory, i.e. the 
  directory containing generator handlers
- `--json-config` specifies the name of the JSON file containing the test configuration parameters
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
generation- with an input JSON file that contains the test **configuration keys**. 
The configuration keys are test parameters that describe almost every aspect of 
test execution, e.g. handling logic, execution environment parameters, test parameters, etc..

Most configuration keys are common for both active and idle tests, while 
certain are test-specific. These are listed in the following sections. 

Of particular importance are the configuration keys encoded as JSON arrays. 
These keys define the **test iterable parameters**, or the **test dimensions**, 
which means that the test will be repeated for every possible combination of 
their specified values. We are used to say that these dimensions determine the 
**test experimental space**. 

### Configuration keys common for active and idle tests

| Config key                             | type              | description                                      | 
|----------------------------------------|-------------------|--------------------------------------------------|
| `controller_build`                     | string            | executable for building controller (relative to `ctrl-base-dir`) |
| `controller_start`                     | string            | executable for starting controller (relative to `ctrl-base-dir`) |
| `controller_stop`                      | string            | executable for stopping controller (relative to `ctrl-base-dir`) |
| `controller_status`                    | string            | executable for querying controller status (relative to `ctrl-base-dir`) |
| `controller_clean`                     | string            | executable for cleaning up controller (relative to `ctrl-base-dir`) |
| `controller_logs_dir`                  | string            | controllers logs directory (relative to `ctrl-base-dir`) |
| `controller_rebuild`                   | boolean           | whether to build controller during test initialization |
| `controller_cleanup`                   | boolean           | whether to cleanup controller after test completion |
| `controller_name`                      | string            | descriptive name for controller |
| `controller_restart`                   | boolean           | whether to restart or not controller between consecutive test iterations |
| `controller_ip`                        | string            | controller IP address where OF switches should connect |
| `controller_port`                      | number            | controller port number where OF switches should connect |
| `controller_cpu_shares`                | number            | the percentage of total system cpus that should be allocated to controller |
| `generator_build`                      | string            | executable for building generator (relative to `gen-base-dir`) |
| `generator_run`                        | string            | executable for running generator (relative to `gen-base-dir`) |
| `generator_clean`                      | string            | executable for cleaning up generator (relative to `gen-base-dir`) |
| `generator_rebuild`                    | boolean           | whether to build generator during test initialization |
| `generator_cleanup`                    | boolean           | whether to cleanup generator after test completion |
| `generator_name`                       | string            | descriptive name for generator |
| `generator_simulated_hosts`            | array of numbers  | number of hosts (MACs) simulated by the generator |
| `generator_switches_per_thread`        | array of numbers  | number of OF switches simulated per generator thread |
| `generator_threads`                    | array of numbers  | number of total generator threads |
| `generator_thread_creation_delay_ms`   | array of numbers  | delay (in msec) between creation of consecutive threads |
| `generator_delay_before_traffic_ms`    | array of numbers  | delay (in msec) before generator threads start transmitting OF traffic |
| `generator_mode`                       | string            | generator mode (one of "Latency" or "Throughput") |
| `generator_internal_repeats`           | number            | number of internal iterations during traffic transmission where performance and other statistics are sampled |
| `generator_warmup`                     | number            | number of initial internal iterations that should be treated as "warmup" and  are not considered when computing aggregate performance results |
| `generator_ms_per_test`                | number            | duration (in msec) of generator internal iteration |
| `generator_cpu_shares`                 | number            | the percentage of total system cpus that should be allocated to generator |
| `java_opts`                            | array of strings  | Java options to initialize `JAVA_OPTS` env variable |
| `plots`                                | array of plot objects  | configurations for plots to be produced after the test |


### Configuration keys specific to active test only

| Config key                             | type              | description                                      | 
|----------------------------------------|-------------------|--------------------------------------------------|
| `test_repeats`                         | number            | number of external iterations for a test, i.e. the number of times a test should be repeated to derive aggregate results (average, min, max, etc.) |


### Configuration keys specific to idle test only 


| Config key                             | type              | description                                      | 
|----------------------------------------|-------------------|--------------------------------------------------|
| `controller_restconf_port`             | number            | controller RESTCONF port number |
| `controller_restconf_user`             | string            | controller RESTCONF username |
| `controller_restconf_password`         | string            | controller RESTCONF password |

### Plot configuration 

See the [plotting](https://github.com/intracom-telecom-sdn/nstat/wiki/Plotting) page.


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

### Active test result keys

| Result key                             | type              | description                                      | 
|----------------------------------------|-------------------|--------------------------------------------------|
| `global_sample_id`                     | number            | unique (serial) ID for this sample             |
| `timestamp`                            | number            | unique timestamp for this sample               |
| `date`                                 | string            | date this sample was taken                     |
| `test_repeats`                         | number            | number of times the test was repeated (for reliability reasons) |
| `repeat_id`                            | number            | ID for the external iteration of this sample   |
| `generator_internal_repeats`           | number            | number of internal iterations during traffic transmission where performance and other statistics were sampled |
| `internal_repeat_id`                   | number            | ID for the internal generator iteration corresponding to this sample   |
| `throughput_responses_sec`             | number            | ** controller measured throughput (responses/sec) ** |
| `generator_simulated_hosts`            | number            | number of hosts (MACs) simulated by the generator |
| `generator_switches`                   | number            | total number of generator simulated switches (equals to #threads*#switches_per_thread  |
| `generator_threads`                    | number            | number of total generator threads |
| `generator_switches_per_thread`        | number            | number of OF switches simulated per generator thread |
| `generator_thread_creation_delay_ms`   | number            | delay (in msec) between creation of consecutive threads |
| `generator_delay_before_traffic_ms`    | number            | delay (in msec) before generator threads start transmitting OF traffic |
| `generator_ms_per_test`                | number            | duration (in msec) of generator internal iteration |
| `generator_warmup`                     | number            | number of initial internal iterations that were treated as "warmup" and  are not considered when computing aggregate performance results |
| `generator_mode`                       | string            | generator mode  |
| `controller_ip`                        | string            | controller IP address where OF switches were  connected |
| `controller_port`                      | number            | controller port number where OF switches should connect |
| `controller_restart`                   | boolean           | whether controller was restarting between consecutive test iterations |
| `controller_java_xopts`                | array of strings  | controller Java optimization flags (`-X`)      |
| `controller_cwd`                       | number            | controller current working directory           |
| `one_minute_load`                      | number            | one-minute average system load                 |
| `five_minute_load`                     | number            | five-minute average system load                |
| `fifteen_minute_load`                  | number            | fifteen-minute average system load             |
| `used_memory_bytes`                    | number            | system used memory in bytes                    |
| `total_memory_bytes`                   | number            | system total memory in bytes                   |
| `controller_cpu_system_time`           | number            | CPU system time for controller  |
| `controller_cpu_user_time`             | number            | CPU user time for controller  |
| `controller_num_threads`               | number            | number of controller threads measured when this sample was taken  |
| `controller_num_fds`                   | number            | number of open file descriptors measured when this sample was taken  |


### Idle test result keys

| Result key                             | type              | description                                      | 
|----------------------------------------|-------------------|--------------------------------------------------|
| `global_sample_id`                     | number            | unique (serial) ID for this sample             |
| `timestamp`                            | number            | unique timestamp for this sample               |
| `date`                                 | string            | date this sample was taken                     |
| `generator_internal_repeats`           | number            | number of internal iterations during traffic transmission where performance and other statistics were sampled |
| `bootup_time_secs`                     | number            | **time (secs) where the expected number of switches for this test were all discovered** |
| `discovered_switches`                  | number            | **number of switches discovered for this test sample** |
| `generator_simulated_hosts`            | number            | number of hosts (MACs) simulated by the generator |
| `generator_switches`                   | number            | total number of generator simulated switches (equals to #threads*#switches_per_thread  |
| `generator_threads`                    | number            | number of total generator threads |
| `generator_switches_per_thread`        | number            | number of OF switches simulated per generator thread |
| `generator_thread_creation_delay_ms`   | number            | delay (in msec) between creation of consecutive threads |
| `generator_ms_per_test`                | number            | duration (in msec) of generator internal iteration |
| `generator_warmup`                     | number            | number of initial internal iterations that were treated as "warmup" and  are not considered when computing aggregate performance results |
| `generator_mode`                       | string            | generator mode  |
| `controller_ip`                        | string            | controller IP address where OF switches were  connected |
| `controller_port`                      | number            | controller port number where OF switches should connect |
| `controller_restart`                   | boolean           | whether controller was restarting between consecutive test iterations |
| `controller_java_xopts`                | array of strings  | controller Java optimization flags (`-X`)      |
| `controller_cwd`                       | number            | controller current working directory           |
| `one_minute_load`                      | number            | one-minute average system load                 |
| `five_minute_load`                     | number            | five-minute average system load                |
| `fifteen_minute_load`                  | number            | fifteen-minute average system load             |
| `used_memory_bytes`                    | number            | system used memory in bytes                    |
| `total_memory_bytes`                   | number            | system total memory in bytes                   |
| `controller_cpu_system_time`           | number            | CPU system time for controller  |
| `controller_cpu_user_time`             | number            | CPU user time for controller  |
| `controller_num_threads`               | number            | number of controller threads measured when this sample was taken  |
| `controller_num_fds`                   | number            | number of open file descriptors measured when this sample was taken  |



