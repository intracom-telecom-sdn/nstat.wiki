# Southbound idle scalability tests with multithreaded Cbench

## Test description

The sb_idle_scalability_mtcbench test boots gradually bigger topologies in
idle mode and queries for installed switches, using northbound RESTCONF calls.
Discovered switches and discovery (installation) times are then reported. The
switches connected to the controller are idle in the sense that they do not
initiate any OpenFlow traffic, but rather respond to messages sent by the
controller (bootup functions, handshakes, statistics, etc.).

![](images/sample_results/sb_idle_scalability_mtcbench/sb_idle_scalability_mtcbench.png)

The goal of idle tests is to investigate the controller **idle switch
scalability**, i.e. the ability to sustain a switch topology for various
switch numbers.
Specifically, the objectives are:
- to find the largest possible number of active connections a controller
  can **accept** and **maintain**
- to find the combination of boot-up-related configuration keys that leads
  to the **fastest successful network boot-up**. We consider a boot-up
  as successful when all network switches have become visible to the
  controller.

Southbound idle mtcbench and cbench tests are implemented in
`sb_idle_cbench.py` and different types of tests in this category
can be selected from the option `--test` of the
main testing environment. The available types are the following.

* `sb_idle_scalability_mtcbench` to run a mtcbench test
* `sb_idle_scalability_cbench` to run a cbench test

The `_mtcbench` or `_cbench` suffix, describes the generator we use for
our test and MT-Cbench is a multithreaded variation Cbench.

To run a sample idle switch scalability test, we also have to define a
configuration file, using the parameter

```bash
--json-config=stress_test/sample_test_confs/sb_idle_scalability_mtcbench.json
```

Note that the suffix of the `mtcbench` tests is _mtcbench.json. Subsequently if
we want to run a `cbench` test we are going to use the files with _cbench.json
suffix.

These JSON files in `stress_test/sample_test_confs` folder contain
sample configurations for this family of tests. For larger-scale stress
tests, have a look at the corresponding files in the
`stress_test/stress_test_confs` folder.

Idle tests can only be of scalability type. With this we mean that the main
investigated test dimension is the size of the idle network topology, that is
connected on the controller's southbound interface. For more detailed
information, refer to the Functionality section.

## sb_idle_scalability_mtcbench functionality

Idle switch scalability scenarios can be implemented by specifying multiple
values in at least one of the following [configuration keys](https://github.com/intracom-telecom-sdn/nstat/wiki/nstat#configuration-keys):
- `generator_threads`
- `generator_switches_per_thread`
- `generator_thread_creation_delay_ms`

These keys determine the parameters for **progressively** booting switches
into an SDN network, allowing in this way to find the combination for
optimally booting a topology of certain size. Also, by changing parameters of
`generator_threads` and `generator_switches_per_thread`, we define the overall
number of network nodes (topology size), connected on the controller. This number
is equal to (`generator_threads` * `generator_switches_per_thread`).

To plot some performance metric, e.g. network boot-up time, as switches
scale, the `x_axis_key` in the `plot` object key could be set to
`generator_switches` [result key](https://github.com/intracom-telecom-sdn/nstat/wiki/nstat#idle-test-result-keys)
and the `y_axis_key` to the corresponding metric key (`bootup_time_secs`, in
this case).

In order to prevent switches from initiating traffic, a large value should
be provided to the `generator_delay_before_traffic_ms` configuration
key to prevent the generator threads from sending traffic between the
discovery deadline has ended.

Currently, the idle test supports only the OpenDaylight (Helium and Lithium)
controllers, due to the way the controller is being queried for installed
switches (RESTCONF API). In general, it has been used with OpenDaylight and
Cbench/MT-Cbench. To run with other controllers/generators, please have a look
at the [code design](https://github.com/intracom-telecom-sdn/nstat/wiki/code-design)
page to see conventions assumed.

Note that both Cbench and MT-Cbench do not emulate realistic topologies,
since emulated switches behave as they were isolated from each other,
ignoring any LLDP messages from the controller. In this sense, results
may vary from more realistic scenarios where complex generators could
be used to emulate topologies. In order to create a more realistic testing
environment we created a mininet based variation of this test. For more details
see [sb_idle_scalability_mininet](https://github.com/intracom-telecom-sdn/nstat/wiki/nstat#sb_idle_scalability_mininet) test.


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
| `controller_statistics_period_ms`      | array of numbers       | controller different statistics period values (in (ms)) |
| `controller_cpu_shares`                | number                 | the percentage of total system cpus that should be allocated to controller |
| `generator_build`                      | string                 | executable for building generator (relative to `sb-gen-base-dir`) |
| `generator_run`                        | string                 | executable for running generator (relative to `sb-gen-base-dir`) |
| `generator_clean`                      | string                 | executable for cleaning up generator (relative to `sb-gen-base-dir`) |
| `generator_rebuild`                    | boolean                | whether to build generator during test initialization |
| `generator_cleanup`                    | boolean                | whether to cleanup generator after test completion |
| `generator_name`                       | string                 | descriptive name for generator |
| `generator_simulated_hosts`            | array of numbers       | number of hosts (MACs) simulated by the generator |
| `generator_threads`                    | array of numbers       | number of total generator threads |
| `generator_switches_per_thread`        | array of numbers       | number of OF switches simulated per generator thread |
| `generator_thread_creation_delay_ms`   | array of numbers       | delay (in (ms)) between creation of consecutive threads |
| `generator_delay_before_traffic_ms`    | numbers                | delay (in (ms)) before generator threads start transmitting OF traffic |
| `generator_mode`                       | string                 | generator mode (one of "Latency" or "Throughput") |
| `generator_warmup`                     | number                 | number of initial internal iterations that should be treated as "warmup" and  are not considered when computing aggregate performance results |
| `generator_ms_per_test`                | number                 | duration (in (ms)) of generator internal iteration |
| `generator_internal_repeats`           | number                 | number of internal iterations during traffic transmission where performance and other statistics are sampled |
| `generator_cpu_shares`                 | number                 | the percentage of total system cpus that should be allocated to generator |
| `java_opts`                            | array of strings       | Java options to initialize `JAVA_OPTS` env variable |
| `plots`                                | array of plot objects  | configurations for plots to be produced after the test |


### Plot configuration

See the [plotting](https://github.com/intracom-telecom-sdn/nstat/wiki/plotting)
page.

## Result Keys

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
| `generator_internal_repeats`           | number            | number of internal iterations during traffic transmission where performance and other statistics were sampled |
| `bootup_time_secs`                     | number            | **time (s) where the expected number of switches for this test were all discovered** |
| `discovered_switches`                  | number            | **number of switches discovered for this test sample** |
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


## Sample experimental results

Tests involving (and not) controller's datastore operation have been executed.

*  Datastore tests: operations on controller's datastore take place,
(use of `start_droptestDS.sh`) controller start handler.
*  RPC tests: operations on controller's datastore DO NOT take place,
(use of `start_droptestRPC.sh`) controller start handler.

Sample experimental results are shown below.

![](images/sample_results/sb_idle_scalability_mtcbench/throughput_lithium_DS_sb_idle_scalability_mtcbench.png)


![](images/sample_results/sb_idle_scalability_mtcbench/throughput_lithium_RPC_sb_idle_scalability_mtcbench.png)

