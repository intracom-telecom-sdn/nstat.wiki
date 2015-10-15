# Switch scalability test with idle MT-Cbench switches

## Test description

The sb_idle_scalability_mtcbench test boots gradually bigger topologies in
idle mode and queries for installed switches, using NorthBound RESTCONF calls.
Discovered switches and discovery (installation) times are then reported. The
switches connected to the controller are idle in the sense that they do not
initiate any OpenFlow traffic, but rather respond to messages sent by the
controller (bootup functions, handshakes, statistics, etc.).

![](images/sample_results/switch_scalability_idle_mtcbench_switches/sb_idle_scalability_mtcbench.png)

The goal of idle tests is to investigate the controller **idle switch
scalability**, i.e. the ability to sustain a switch topology for various
switch numbers.
Specifically, the objectives are:
- to find the largest possible number of active connections a controller
  can **accept** and **maintain**
- to find the combination of boot-up-related configuration keys that leads
  to the **fastest successful network boot-up**. We consider a boot-up
  as successful when all network switches have become visible in the 
  operational datastore of the controller.

In order to find the number of switches in the operational datastore of the 
controller we make queries, using NorthBound RESTCONF calls (RESTCONF API). 
Yet these RESTCONF calls are specific to OpenDaylight controller. Currently, 
sb_idle_scalability_mtcbench test supports only the OpenDaylight (Helium and Lithium) 
controllers, due to the way the controller is being queried for installed switches . 

Note that both Cbench and MT-Cbench do not emulate realistic topologies,
since emulated switches behave as they were isolated from each other,
ignoring any LLDP messages from the controller. In this sense, results
may vary from more realistic scenarios where complex generators could
be used to emulate topologies. In order to create a more realistic testing
environment we created a mininet based variation of this test. For more details
see [sb_idle_scalability_mininet](https://github.com/intracom-telecom-sdn/nstat/wiki/nstat#sb_idle_scalability_mininet) 
test.

## Usage

A switch scalability test with active MT-Cbench switches can be started by
specifying the following options in NSTAT command line:

- `--test=sb_idle_scalability_cbench`
- `--sb-generator-base-dir=<Cbench dir>`

Under the `stress_test/sample_test_confs/` directory, the JSON files ending in
`_sb_idle_scalability_cbench` can be handled as template configuration files
for this kind of test scenario. You can specify them to the `--json-config` option to run
a sample test. For larger-scale stress tests, have a look at the corresponding
files under the `stress_test/stress_test_confs/` directory.


## Configuration keys

The configuration keys that must be specified in the JSON configuration file are:

| Config key                             | type                   | description                                      |
|:---------------------------------------|:-----------------------|:--------------------------------------------------|
| `controller_build_handler`             | string                 | executable for building controller (relative to `ctrl-base-dir`) |
| `controller_start_handler`             | string                 | executable for starting controller (relative to `ctrl-base-dir`) |
| `controller_stop_handler`              | string                 | executable for stopping controller (relative to `ctrl-base-dir`) |
| `controller_status_handler`            | string                 | executable for querying controller status (relative to `ctrl-base-dir`) |
| `controller_clean_handler`             | string                 | executable for cleaning up controller (relative to `ctrl-base-dir`) |
| `controller_statistics_handler`        | string                 | executable for changing the period that the controller collects topology statistics (relative to `ctrl-base-dir`) |
| `controller_logs_dir`                  | string                 | controllers logs directory (relative to `ctrl-base-dir`) |
| `controller_rebuild`                   | boolean                | whether to build controller during test initialization |
| `controller_cleanup`                   | boolean                | whether to cleanup controller after test completion |
| `controller_name`                      | string                 | descriptive name for controller |
| `controller_ip`                        | string                 | controller IP address where OF switches should connect |
| `controller_port`                      | number                 | controller port number where OF switches should connect |
| `controller_restconf_port`             | number                 | controller RESTCONF port number |
| `controller_restconf_user`             | string                 | controller RESTCONF user name |
| `controller_restconf_password`         | string                 | controller RESTCONF password |
| `controller_cpu_shares`                | number                 | the percentage of total system cpus that should be allocated to controller |
| `generator_build`                      | string                 | executable for building generator (relative to `sb-gen-base-dir`) |
| `generator_run`                        | string                 | executable for running generator (relative to `sb-gen-base-dir`) |
| `generator_clean`                      | string                 | executable for cleaning up generator (relative to `sb-gen-base-dir`) |
| `generator_rebuild`                    | boolean                | whether to build generator during test initialization |
| `generator_cleanup`                    | boolean                | whether to cleanup generator after test completion |
| `generator_name`                       | string                 | descriptive name for generator |
| `generator_simulated_hosts`            | array of numbers       | __number of hosts (MACs) simulated by the generator__ |
| `generator_threads`                    | array of numbers       | __number of total generator threads__ |
| `generator_switches_per_thread`        | array of numbers       | __number of OF switches simulated per generator thread__ |
| `generator_thread_creation_delay_ms`   | array of numbers       | __delay (in (ms)) between creation of consecutive threads__ |
| `controller_statistics_period_ms`      | array of numbers       | __controller different statistics period values (in (ms))__ |
| `generator_delay_before_traffic_ms`    | numbers                | delay (in (ms)) before generator threads start transmitting OF traffic |
| `generator_mode`                       | string                 | generator mode (one of "Latency" or "Throughput") |
| `generator_warmup`                     | number                 | number of initial internal iterations that should be treated as "warmup" and  are not considered when computing aggregate performance results |
| `generator_ms_per_test`                | number                 | duration (in (ms)) of generator internal iteration |
| `generator_internal_repeats`           | number                 | number of internal iterations during traffic transmission where performance and other statistics are sampled |
| `generator_cpu_shares`                 | number                 | the percentage of total system cpus that should be allocated to generator |
| `java_opts`                            | array of strings       | Java options to initialize `JAVA_OPTS` env variable |
| `plots`                                | array of plot objects  | configurations for plots to be produced after the test |

The array-valued configuration keys shown in bold are the test dimensions of the
test scenario. The stress test will be repeated over all possible combinations
of their values.

The most important configuration keys are:
- `generator_threads`
- `generator_switches_per_thread`
- `generator_thread_creation_delay_ms`

These keys determine the parameters for **progressively** booting switches
into an SDN network, allowing in this way to find the combination of values for
booting a topology of certain size, optimally. The values of
`generator_threads` and `generator_switches_per_thread`, define the overall
number of network nodes (topology size), connected on the controller. This number
is equal to (`generator_threads` * `generator_switches_per_thread`).

In order to prevent switches from initiating traffic, a large value should
be provided to the `generator_delay_before_traffic_ms` configuration
key to prevent the generator threads from sending traffic between the
discovery deadline has ended.

### Plot configuration

See the [plotting](https://github.com/intracom-telecom-sdn/nstat/wiki/plotting)
page.

## Result Keys

The result keys produced by this kind of test scenario and which can be used
subsequently to generate custom plots, are the following:

| Result key                             | type              | description                                      |
|:---------------------------------------|:------------------|:--------------------------------------------------|
| `global_sample_id`                     | number            | unique (serial) ID for this sample             |
| `timestamp`                            | number            | unique timestamp for this sample               |
| `date`                                 | string            | date this sample was taken                     |
| `generator_internal_repeats`           | number            | number of internal iterations during traffic transmission where performance and other statistics were sampled |
| `bootup_time_secs`                     | number            | __time (s) where the expected number of switches for this test were all discovered__ |
| `discovered_switches`                  | number            | __number of switches discovered for this test sample__ |
| `generator_simulated_hosts`            | number            | number of hosts (MACs) simulated by the generator |
| `generator_switches`                   | number            | total number of generator simulated switches (equals to #threads*#switches_per_thread  |
| `generator_threads`                    | number            | number of total generator threads |
| `generator_switches_per_thread`        | number            | number of OF switches simulated per generator thread |
| `generator_thread_creation_delay_ms`   | number            | delay (in (ms)) between creation of consecutive threads |
| `generator_delay_before_traffic_ms`    | number            | delay (in (ms)) before we start sending generated traffic (In this test we set this parameter to a big value and we stop the generator before it actually starts generating trafic) |
| `generator_ms_per_test`                | number            | duration (in (ms)) of generator internal iteration |
| `generator_warmup`                     | number            | number of initial internal iterations that were treated as "warmup" and  are not considered when computing aggregate performance results |
| `generator_mode`                       | string            | generator mode (Latency or Throughput) |
| `generator_cpu_shares`                 | string            | the percentage of total system cpus that should be allocated to generator |
| `controller_ip`                        | string            | controller IP address where OF switches were  connected |
| `controller_port`                      | number            | controller port number where OF switches should connect |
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
| `controller_num_fds`                   | number            | number of controller open files |
| `controller_statistics_period_ms`      | number            | the interval (in (ms)) of the statistics period of the controller  |

The result key in bold (`bootup_time_secs`) is the main performance
metric produced by this test scenario. Another important parameter is 
`discovered_switches`. In success test cases the value of this result key 
must be the same with `mininet_size`.

## Sample experimental results

The following figures show sample results from switch scalability stress tests
with the OpenDaylight controller operating in two modes:

- _RPC mode_: the controller is configured to directly reply to the switches
with a predefined Flow-Mod message at the OpenFlow plugin level (use of
`start_droptestRPC.sh` handler)
- _DataStore mode_: the controller additionally performs updates in its
DataStore (use of `start_droptestDS.sh` handlers)

![](images/sample_results/switch_scalability_idle_mtcbench_switches/throughput_lithium_DS_sb_idle_scalability_mtcbench.png)


![](images/sample_results/switch_scalability_idle_mtcbench_switches/throughput_lithium_RPC_sb_idle_scalability_mtcbench.png)

