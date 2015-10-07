# Switch scalability test with idle Mininet switches

## Test description

Southbound idle tests with Mininet are implemented by the `sb_idle_mininet.py`
module. The purpose of this test is to examine how many idle switches
the Opendaylight controller can sustain.

These series of tests is called
*  southbound: because ...
*  idle: because ...
*  scalability: because ...

![](images/sample_results/sb_idle_scalability_mininet/sb_idle_scalability_mininet.png)

Switches of a Mininet  topology comprise the most realistic software switch
available at the moment within the SDN industry. Therefore, such a test is
expected to give reasonable results regarding controller's performance.

Southbound idle Mininet tests are implemented in `sb_idle_mininet.py`. Different
types of tests in this category can be selected from the option `--test` of the
main testing environment. Available types are:

* `sb_idle_scalability_mininet`

This test is identical to [`sb_idle_scalability_mtcbench`](https://github.com/intracom-telecom-sdn/nstat/wiki/nstat#sb_idle_scalability_mtcbench) test. The only difference is the tool used
for the creation of the topology. In this case we use Mininet as a front end, in order to create
a topology based on `OpenVSwitches`.

To run a sample idle switch scalability test, we also have to define a
configuration file, using the parameter
```bash
--json-config=stress_test/sample_test_confs/sb_idle/*_sb_idle_scalability_mininet.json
````
(we can use any `json` file with the suffix _sb_idle_scalability_mininet.json).

These JSON files in `stress_test/sample_test_confs` folder contain
sample configurations for this family of tests. For larger-scale stress
tests, have a look at the corresponding files in the
`stress_test/stress_test_confs` folder.

For more detailed information, refer to the Functionality section.

## sb_idle_scalability_mininet functionality

Just like all idle tests (see [sb_idle_scalability_mtcbench](https://github.com/intracom-telecom-sdn/nstat/wiki/Southbound-idle-scalability-mtcbench)), the topology network elements, do not initiate
any OpenFlow traffic, but rather respond to messages sent by the controller
(bootup functions, handshakes, statistics, etc.). Compared to `sb_idle_scalability_mtcbench`, 
the specific idle test uses as tool for the creation of the testing topologies, 
[mininet_custom_topologies](https://github.com/intracom-telecom-sdn/nstat/wiki/mininet_custom_topologies), 
while `sb_idle_scalability_mtcbench` uses MT-Cbench for this task. The 
mininet_custom_topologies is a REST server, capable of starting and managing 
topologies based on Mininet Low-level API 
([Understanding the Mininet API](https://github.com/mininet/mininet/wiki/Introduction-to-Mininet#apilevels))
and OpenVSwitch as a network element. Apart from the tool used for the
creation of the topology, the rest testing procedure is the same with
`sb_idle_scalability_mtcbench`.


## Configuration keys

A test is described end-to-end -from controller/Mininet management to report
generation- with an input JSON file that contains the test **configuration keys**.
The configuration keys are test parameters that describe almost every aspect of
test execution, e.g. handling logic, execution environment parameters, test
parameters, etc..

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
| `controller_restconf_port`             | number            | controller RESTCONF port number |
| `controller_restconf_user`             | string            | controller RESTCONF user name |
| `controller_restconf_password`         | string            | controller RESTCONF password |
| `controller_statistics_period_ms`      | array of numbers  | controller different statistics period values (in (ms)) |
| `controller_cpu_shares`                | number            | the percentage of total system cpus that should be allocated to controller |
| `minininet_boot_handler`               | string            | Executable that boots up a Mininet server at a remote Mininet VM |
| `mininet_stop_switches_handler`        | string            | executable that stops a Mininet topology |
| `minininet_get_switches_handler`       | string            | executable that retrieves the number of booted switches from the Mininet server |
| `mininet_start_topo_handler`           | string            | executable that stops a Mininet topology |
| `mininet_init_topo_handler`            | string            | executable that initializes a Mininet topology |
| `minininet_server_rest_port`           | number            | the port that Mininet server will listen to |
| `mininet_ip`                           | string            | Mininet IP address. There should be a Mininet VM up and running at this IP |
| `mininet_ssh_port`                     | string            | ssh port of the Mininet vm|
| `mininet_username`                     | string            | Mininet VM username for ssh login. |
| `mininet_password`                     | string            | Mininet VM password for ssh login. |
| `mininet_size`                         | array of numbers  | number of Mininet switches |
| `mininet_topology_type`                | array of strings  | type of Mininet topology {RingTopo, LinearTopo, DisconnectedTopo} |
| `mininet_hosts_per_switch`             | array of numbers  | number of Mininet hosts per switch |
| `mininet_group_size`                   | array of numbers  | size of a group of switches  |
| `mininet_group_delay_ms`               | array of numbers  | delay between different switches groups (in (ms)) |
| `java_opts`                            | array of strings  | java options parameters (we use this usually to define java VM memory and garbage collector configuration) |
| `plots`                                | array of plot objects  | configurations for plots to be produced after the test |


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
| `bootup_time_secs`                     | number            | Topology Bootup Time. This is the time interval (in seconds) between the start of topology elements until the controller topology discovery from datastore.  |
| `discovered_switches`                  | number            | The number of discovered switches from controller  |
| `mininet_size`                         | number            | number of Mininet switches connected to the controller |
| `mininet_topology_type`                | string            | the Mininet topology type we have created {RingTopo, LinearTopo, DisconnectedTopo} |
| `mininet_hosts_per_switch`             | number            | number of Mininet hosts per switch |
| `mininet_group_size`                   | number            | size of a group of switches |
| `mininet_group_delay_ms`               | number            | delay between different switches groups (in (ms)) |
| `controller_ip`                        | string            | controller IP address where OF switches were  connected |
| `controller_port`                      | number            | controller port number where OF switches should connect |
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
| `controller_statistics_period_ms`      | number            | the interval (in (ms)) of the statistics period of the controller  |


## Sample experimental results

Sample experimental results for this test are shown below

![](images/sample_results/sb_idle_scalability_mininet/throughput_lithium_sb_idle_scalability_mininet.png)


