# Southbound active stability tests with multithreaded Cbench

## Test description

In this tests we want to investigate how stable the controller's performance
remain, through time, when we perform the same performance test repeatedly.

These series of tests is called
*  southbound: because ...
*  active: because ...
*  stability: because ...


The parameter we use to make these repeats, is `generator_internal_repeats`
[configuration key](https://github.com/intracom-telecom-sdn/nstat/wiki/NSTAT#configuration-keys),
which determines how many times the generator will stress the controller
with southbound traffic, using the same traffic generation parameters.

Apart from this parameter we also have as an option for repeating a test, to use
the parameter `test_repeats`. Yet, there is a significant difference between
these two configuration parameters, that we are going to analyze in
`sb_active_stability_mtcbench functionality` section. If we multiply the
repeats of a test with `generator_ms_per_test`, we will get the overall test
execution time. By setting the `x_axis_key` of the plots to some globally
ascending [result key](https://github.com/intracom-telecom-sdn/nstat/wiki/NSTAT#active-test-result-keys)
like `global_sample_id` or `timestamp`, we can plot performance and other trends
in time.

Southbound active mtcbench and cbench tests are implemented in
`sb_active_cbench.py` and different types of tests in this category
can be selected from the option `--test` of the
main testing environment. The available types are the following.

* `sb_active_stability_mtcbench` to run an mtcbench test
* `sb_active_stability_cbench` to run a cbench test

The `_mtcbench` or `_cbench` suffix, describes the generator we use for
our test and `mtcbench` is a multithreaded variation `cbench`.

To run a sample active switch stability test, we also have to define a
configuration file, using the parameter
`--json-config=stress_test/sample_test_confs/*_sb_active_stability_mtcbench.json`
Note that the suffix of the `mtcbench` tests is _mtcbench.json. Subsequently if
we want to run a `cbench` test we are going to use the files with _cbench.json
suffix.

These JSON files in `stress_test/sample_test_confs` folder contain
sample configurations for this family of tests. For larger-scale stress
tests, have a look at the corresponding files in the
`stress_test/stress_test_confs` folder.


For more detailed information, refer to the `Functionality` section.

## sb_active_stability_mtcbench functionality

For these tests we use as generator MT-Cbench/Cbench in order to create an emulated
network topology, connected on the southbound controller's interface. The
network nodes, in this category of tests are active, which means that they
send traffic of `Packet_in ` events to the controller and triggers responses of
flow modifications, as an answer from the controller towards these `Packet_in`
events. These events are defined in the `OpenFlow` protocol, which is used for
the communication between the `OpenFlow` enabled network nodes and the
controller. What we measure here is the capacity of the controller to serve
`Packet_in` events and if this remains stable through time, when repeatedly
receives a vast amount of such events. The corresponding metric result key is
`throughput_responses_sec` (the controller responses in one second).

In stability tests we keep the topology network size stable. The parameters
that define the overall number of network nodes (topology size), connected
on the controller are `generator_threads` and `generator_switches_per_thread`.
This number is equal to (`generator_threads` * `generator_switches_per_thread`).
We keep these parameters stable throughout the repetitions of the test.

Apart from responses to `Packet_in` events, controller sends other messages too.
Network nodes, respond to these messages, sent by the controller, such as
(bootup functions, handshakes, statistics, etc.). Note that both Cbench and
MT-Cbench do not emulate realistic topologies, since emulated network nodes
behave as they were isolated from each other, ignoring any LLDP messages from
the controller.

At every test iteration, a monitor thread is created to observe generator
thread output. Whenever the generator thread reports some interesting output
(e.g. controller throughput) after each internal iteration, the monitor thread
records it and samples additional statistics. All this info makes up an
experiment **sample** and is appended to a global samples list. The execution
flow is also depicted in the following figure.

![Active test execution](images/active_test.png)

The rationale behind having a separate monitor thread is to be able to make
**accurate stability measurements**. When the generator is configured to run
multiple internal loops (`generator_internal_repeats` key) without being
externally restarted, it emulates a network topology that never changes. On
the contrary, when it is being restarted externally (this happens when
we use `test_repeats` configuration parameter), it emulates a
scenario of continuous disconnections/reconnections of the whole network,
which is not helpful for estimating stability.
In the first case, the only way to sample performance and other statistics
at every internal iteration without extending the generator code,
is to have a background thread "eavesdrop" the generator, take samples on
behalf of it and communicate them to the main context. This is what NSTAT does.

For these test types we have two subcategories, that are given as an option 
from the controller, through the feature of `odl-openflowplugin-drop-test`. 
- RPC drop test
- Datastore drop test
The difference between these two test types is the layers of the controller 
that are tested. In the first case controller is tested on openflow-java and 
openflow-plugin, while in the second case controller is tested up to the Datastore 
component. 

In the next list we see some of the dimensions that we can investigate. More
information about the complete experimental space, is presented in
`Configuration keys` section.
- `controller_statistics_period_ms` configuration key: this parameter
  configures the interval controller sends requests for statistics collection
  from network nodes. These requests consumes processing time from controller
  and southbound bandwidth that have impact on the overall performance. It is a
  parameter that should be investigated from all test types.
- `generator_threads` configuration key: the array with the
  different numbers of threads. Its value remains stable in this kind of test.
- `generator_switches_per_thread` configuration key:
  the array with the different numbers of switches per thread. Its value remains stable
  in this kind of test.
- `generator_thread_creation_delay_ms` configuration key:
  the array with the different delay values between threads creation
- `generator_delay_before_traffic_ms` configuration key:
  the array with the different delay values before threads start traffic
  transmission
- `generator_simulated_hosts` configuration key: the array with
  the different numbers of simulated hosts
- `test_repeats` configuration key: the number that a
  given test is repeated
- `generator_internal_repeats` configuration key: the repeats we do for a
  test without stopping the generator. In this way emulated network nodes stay
  active and connected to the controller, continuously through the test.


## Configuration keys

A test is described end-to-end -from controller/traffic-generator management to
report generation- with an input JSON file that contains the test
**configuration keys**. The configuration keys are test parameters that describe
almost every aspect of test execution, e.g. handling logic, execution
environment parameters, test parameters, etc..

Of particular importance are the configuration keys encoded as JSON arrays.
These keys define the **test iterable parameters**, or the **test dimensions**,
which means that the test will be repeated for every possible combination of
their specified values. We are used to say that these dimensions determine the
**test experimental space**.

| Config key                             | type              | description                                      |
|:---------------------------------------|:------------------|:--------------------------------------------------|
| `controller_build_handler`             | string            | executable for building controller (relative to `ctrl-base-dir`) |
| `controller_start_handler`             | string            | executable for starting controller (relative to `ctrl-base-dir`) |
| `controller_stop_handler`              | string            | executable for stopping controller (relative to `ctrl-base-dir`) |
| `controller_status_handler`            | string            | executable for querying controller status (relative to `ctrl-base-dir`) |
| `controller_clean_handler`             | string            | executable for cleaning up controller directory (relative to `ctrl-base-dir`) |
| `controller_statistics_handler`        | string            | executable for changing the period that the controller collects topology statistics (relative to `ctrl-base-dir`) |
| `controller_logs_dir`                  | string            | controllers logs directory (relative to `ctrl-base-dir`) |
| `controller_rebuild`                   | boolean           | whether to build controller during test initialization |
| `controller_cleanup`                   | boolean           | whether to cleanup controller after test completion |
| `controller_name`                      | string            | descriptive name for controller |
| `controller_ip`                        | string            | controller IP address where OF switches should connect |
| `controller_port`                      | number            | controller port number where OF switches should connect |
| `controller_statistics_period_ms`      | array of numbers  | controller different statistics period values (in `ms`) |
| `controller_cpu_shares`                | number            | the percentage of total system cpus that should be allocated to controller |
| `generator_build_handler`              | string            | executable for building generator (relative to `sb-gen-base-dir`) |
| `generator_run_handler`                | string            | executable for running generator (relative to `sb-gen-base-dir`) |
| `generator_clean_handler`              | string            | executable for cleaning up generator (relative to `sb-gen-base-dir`) |
| `generator_rebuild`                    | boolean           | whether to build generator during test initialization |
| `generator_cleanup`                    | boolean           | whether to cleanup generator after test completion |
| `generator_name`                       | string            | descriptive name for generator |
| `generator_simulated_hosts`            | array of numbers  | number of hosts (MACs) simulated by the generator |
| `generator_switches_per_thread`        | array of numbers  | number of OF switches simulated per generator thread |
| `generator_threads`                    | array of numbers  | number of total generator threads |
| `generator_thread_creation_delay_ms`   | array of numbers  | delay (in `ms`) between creation of consecutive threads |
| `generator_delay_before_traffic_ms`    | array of numbers  | delay (in `ms`) before generator threads start transmitting OF traffic |
| `generator_mode`                       | string            | generator mode (one of "Latency" or "Throughput") |
| `generator_internal_repeats`           | number            | number of internal iterations during traffic transmission where performance and other statistics are sampled |
| `generator_warmup`                     | number            | number of initial internal iterations that should be treated as "warmup" and  are not considered when computing aggregate performance results |
| `generator_ms_per_test`                | number            | duration (in `ms`) of generator internal iteration |
| `generator_cpu_shares`                 | number            | the percentage of total system cpus that should be allocated to generator |
| `java_opts`                            | array of strings  | Java options to initialize `JAVA_OPTS` env variable |
| `plots`                                | array of plot objects  | configurations for plots to be produced after the test |
| `test_repeats`                         | number            | number of external iterations for a test, i.e. the number of times a test should be repeated to derive aggregate results (average, min, max, etc.) |


### Plot configuration

See the [plotting](https://github.com/intracom-telecom-sdn/nstat/wiki/plotting)
page.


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

| Result key                             | type              | description                                      |
|:---------------------------------------|:------------------|:--------------------------------------------------|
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
| `generator_thread_creation_delay_ms`   | number            | delay (in `ms`) between creation of consecutive threads |
| `generator_delay_before_traffic_ms`    | number            | delay (in `ms`) before generator threads start transmitting OF traffic |
| `generator_ms_per_test`                | number            | duration (in `ms`) of generator internal iteration |
| `generator_warmup`                     | number            | number of initial internal iterations that were treated as "warmup" and  are not considered when computing aggregate performance results |
| `generator_mode`                       | string            | generator mode (Latency or Throughput) |
| `controller_ip`                        | string            | controller IP address where OF switches were  connected |
| `controller_port`                      | number            | controller port number where OF switches should connect |
| `controller_restart`                   | boolean           | whether controller was restarting between consecutive test iterations |
| `controller_java_xopts`                | array of strings  | controller Java optimization flags (`-X`)      |
| `one_minute_load`                      | number            | one-minute average system load                 |
| `five_minute_load`                     | number            | five-minute average system load                |
| `fifteen_minute_load`                  | number            | fifteen-minute average system load             |
| `used_memory_bytes`                    | number            | system used memory in bytes                    |
| `total_memory_bytes`                   | number            | system total memory in bytes                   |
| `controller_cpu_shares`                | number            | the percentage of total system cpus that should be allocated to controller |
| `controller_cpu_system_time`           | number            | CPU system time for controller  |
| `controller_cpu_user_time`             | number            | CPU user time for controller  |
| `controller_num_threads`               | number            | number of controller threads measured when this sample was taken  |
| `controller_num_fds`                   | number            | number of open file descriptors measured when this sample was taken  |
| `controller_statistics_period_ms`      | number            | the interval (in `ms`) of the statistics period of the controller  |

## Sample experimental results

Tests involving (and not) controller's datastore operation have been executed.

*  Datastore tests: operations on controller's datastore take place,
(use of `start_droptestDS.sh`) controller start handler.
*  RPC tests: operations on controller's datastore DO NOT take place,
(use of `start_droptestRPC.sh`) controller start handler.

The capability of including in the testing process the controller's datastore, 
is given through `odl-openflowplugin-drop-test` feature. Using the 
`dropAllPackets` flag we can include or exclude controller's datastore.

Sample experimental results are shown below.

![](images/sample_results/sb_active_stability_mtcbench/throughput_lithium_DS_sb_active_stability_mtcbench.png)

![](images/sample_results/sb_active_stability_mtcbench/throughput_lithium_RPC_sb_active_stability_mtcbench.png)

