# Switch scalability test with active MT-Cbench switches

## Test description

This is a switch scalability test with switches emulated using MT-Cbench. Its
target is to explore the maximum number of switches the controller can sustain
while they consistently initiate traffic to it (_active_), and how the controller servicing
throughput scales as more switches are being added. MT-Cbench switches send
artificial OF1.0 Packet-In messages to the controller, which replies with also
artificial OF1.0 Flow-Mod messages; these message types dominate the traffic exchanged
between the switches and the controller. The controller should be configured to
start with the `drop-test` feature installed to be able to reply to MT-Cbench
messages. The emulated switches are arranged in a disconnected topology, meaning
they do not have any interconnection between them. This, along with the limited
protocol support, constitute MT-Cbench a special-purpose OF generator and not a
full-fledged, realistic OF switch emulator.

![](images/sample_results/switch_scalability_active_mtcbench_switches/sb_active_scalability_mtcbench.png)


## Usage

A switch scalability test with active MT-Cbench switches can be started by
specifying the following options in NSTAT command line:

- `--test=sb_active_scalability_mtcbench`
- `--sb-generator-base-dir=<MT-Cbench dir>`

Under the `stress_test/sample_test_confs/` directory, the JSON files ending in
`_sb_active_scalability_mtcbench` can be handled as template configuration files
for this kind of test scenario. You can specify them to the `--json-config` option to run
a sample test. For larger-scale stress tests, have a look at the corresponding
files under the `stress_test/stress_test_confs/` directory.

## Configuration keys

The configuration keys that must be specified in the JSON configuration file are:

| Config key                          | type              | description                                      |
|:------------------------------------|:------------------|:--------------------------------------------------|
| `controller_build_handler`          | string            | executable for building controller (relative to `ctrl-base-dir`) |
| `controller_start_handler`          | string            | executable for starting controller (relative to `ctrl-base-dir`) |
| `controller_stop_handler`           | string            | executable for stopping controller (relative to `ctrl-base-dir`) |
| `controller_status_handler`         | string            | executable for querying controller status (relative to `ctrl-base-dir`) |
| `controller_clean_handler`          | string            | executable for cleaning up controller directory (relative to `ctrl-base-dir`) |
| `controller_statistics_handler`     | string            | executable for changing the period that the controller collects topology statistics (relative to `ctrl-base-dir`) |
| `controller_logs_dir`               | string            | controllers logs directory (relative to `ctrl-base-dir`) |
| `controller_rebuild`                | boolean           | whether to build controller during test initialization |
| `controller_cleanup`                | boolean           | whether to cleanup controller after test completion |
| `controller_name`                   | string            | descriptive name for controller |
| `controller_ip`                     | string            | controller IP address where OF switches should connect |
| `controller_port`                   | number            | controller port number where OF switches should connect |
| `controller_cpu_shares`             | number            | the percentage of total system cpus that should be allocated to controller |
| `generator_build_handler`           | string            | executable for building generator (relative to `sb-gen-base-dir`) |
| `generator_run_handler`             | string            | executable for running generator (relative to `sb-gen-base-dir`) |
| `generator_clean_handler`           | string            | executable for cleaning up generator (relative to `sb-gen-base-dir`) |
| `generator_rebuild`                 | boolean           | whether to build generator during test initialization |
| `generator_cleanup`                 | boolean           | whether to cleanup generator after test completion |
| `generator_name`                    | string            | descriptive name for generator |
| `generator_switches_per_thread`     | array of numbers  | __number of OF switches simulated per generator thread__ |
| `generator_threads`                 | array of numbers  | __number of total generator threads__ |
| `generator_thread_creation_delay_ms`| array of numbers  | __delay (in ms) between creation of consecutive threads__ |
| `generator_delay_before_traffic_ms` | array of numbers  | __delay (in ms) before generator threads start transmitting OF traffic__ |
| `generator_simulated_hosts`         | array of numbers  | __number of hosts (MACs) simulated by the generator__ |
| `controller_statistics_period_ms`   | array of numbers  | __controller different statistics period values (in ms)__ |
| `generator_mode`                    | string            | generator mode (one of "Latency" or "Throughput") |
| `generator_internal_repeats`        | number            | number of internal iterations during traffic transmission where performance and other statistics are sampled |
| `generator_warmup`                  | number            | number of initial internal iterations that should be treated as "warmup" and  are not considered when computing aggregate performance results |
| `generator_ms_per_test`             | number            | duration (in ms) of generator internal iteration |
| `generator_cpu_shares`              | number            | the percentage of total system cpus that should be allocated to generator |
| `java_opts`                         | array of strings  | Java options to initialize `JAVA_OPTS` env variable |
| `test_repeats`                      | number            | number of external iterations for a test, i.e. the number of times a test should be repeated to derive aggregate results (average, min, max, etc.) |
| `plots`                             | array of plot objects  | configurations for plots to be produced after the test |

The array-valued configuration keys shown in bold are the test dimensions of the
test scenario. The stress test will be repeated over all possible combinations
of their values.

The most important configuration keys are 
- `generator_threads`
- `generator_switches_per_thread`
- `generator_thread_creation_delay_ms`

These keys determine the parameters for **progressively** booting switches
into an SDN network, allowing in this way to find the combination of values for
booting a topology of certain size, optimally. The values of
`generator_threads` and `generator_switches_per_thread`, define the overall
number of network nodes (topology size), connected on the controller. This number
is equal to (`generator_threads` * `generator_switches_per_thread`).

### Plot configuration

See the [plotting](https://github.com/intracom-telecom-sdn/nstat/wiki/plotting)
page.


## Result keys

The result keys produced by this kind of test scenario and which can be used
subsequently to generate custom plots, are the following:


| Result key                             | type              | description                                      |
|:---------------------------------------|:------------------|:--------------------------------------------------|
| `global_sample_id`                     | number            | unique (serial) ID for this sample             |
| `timestamp`                            | number            | unique timestamp for this sample               |
| `date`                                 | string            | date this sample was taken                     |
| `test_repeats`                         | number            | number of times the test was repeated (for reliability reasons) |
| `repeat_id`                            | number            | ID for the external iteration of this sample   |
| `generator_internal_repeats`           | number            | number of internal iterations during traffic transmission where performance and other statistics were sampled |
| `internal_repeat_id`                   | number            | ID for the internal generator iteration corresponding to this sample   |
| `throughput_responses_sec`             | number            | __controller measured throughput (responses/sec)__ |
| `generator_simulated_hosts`            | number            | number of hosts (MACs) simulated by the generator |
| `generator_switches`                   | number            | total number of generator simulated switches (equals to #threads*#switches_per_thread  |
| `generator_threads`                    | number            | number of total generator threads |
| `generator_switches_per_thread`        | number            | number of OF switches simulated per generator thread |
| `generator_thread_creation_delay_ms`   | number            | delay (in ms) between creation of consecutive threads |
| `generator_delay_before_traffic_ms`    | number            | delay (in ms) before generator threads start transmitting OF traffic |
| `generator_ms_per_test`                | number            | duration (in ms) of generator internal iteration |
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
| `controller_statistics_period_ms`      | number            | the interval (in ms) of the statistics period of the controller  |

The result key in bold (`throughput_responses_sec`) is the main performance
metric produced by this test scenario.


## Sample experimental results

The following figures show sample results from switch scalability stress tests
with the OpenDaylight controller operating in two modes:

- _RPC mode_: the controller is configured to directly reply to the switches
with a predefined Flow-Mod message at the OpenFlow plugin level (use of
`start_droptestRPC.sh` handler)
- _DataStore mode_: the controller additionally performs updates in its
DataStore (use of `start_droptestDS.sh` handlers)


![](images/sample_results/switch_scalability_active_mtcbench_switches/throughput_lithium_RPC_sb_active_scalability_mtcbench.png)

![](images/sample_results/switch_scalability_active_mtcbench_switches/throughput_lithium_DS_sb_active_scalability_mtcbench.png)
