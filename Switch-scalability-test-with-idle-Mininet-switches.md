# Switch scalability test with idle Mininet switches

## Test description

Southbound idle tests with Mininet are implemented by the `sb_idle_mininet.py`
module. The purpose of this test is to examine how many idle switches
the Opendaylight controller can sustain.

These series of tests is called
*  southbound: The topology of switches is connected on the southbound 
   interface of the controller
*  idle: The switches do not generete any trafic to the controller. They just 
   respond on controller's standard requests (statistics, hello messages and 
   etchetera), defined in the openflow specification
*  scalability: We gradually have bigger number of switches in the topology. 
   We measure how efficiently the controller manages to discover these topologies

![](images/sample_results/switch_scalability_idle_mininet_switches/sb_idle_scalability_mininet.png)


This test is identical to [`sb_idle_scalability_mtcbench`](https://github.com/intracom-telecom-sdn/nstat/wiki/Switch-scalability-test-with-idle-MT-Cbench-switches#test-description) 
test. The only difference is the generator used for the creation of network 
topology. We used a custom Mininet mininet based topology generator, 
[`Mininet custom topologies`](https://github.com/intracom-telecom-sdn/nstat/wiki/Mininet-custom-topologies).

## Usage

A switch scalability test with Mininet switches can be started by
specifying the following options in NSTAT command line:

- `--test=sb_idle_scalability_mininet`

Under the `stress_test/sample_test_confs/` directory, the JSON files ending in
`_sb_idle_scalability_mininet` can be handled as template configuration files
for this kind of test scenario. You can specify them to the `--json-config` option to run
a sample test. For larger-scale stress tests, have a look at the corresponding
files under the `stress_test/stress_test_confs/` directory.

## Configuration keys

The configuration keys that must be specified in the JSON configuration file are:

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
| `mininet_size`                         | array of numbers  | __number of Mininet switches__ |
| `mininet_topology_type`                | array of strings  | __type of Mininet topology {RingTopo, LinearTopo, DisconnectedTopo}__ |
| `mininet_hosts_per_switch`             | array of numbers  | __number of Mininet hosts per switch__ |
| `mininet_group_size`                   | array of numbers  | __size of a group of switches__  |
| `mininet_group_delay_ms`               | array of numbers  | __delay between different switches groups (in (ms))__ |
| `controller_statistics_period_ms`      | array of numbers  | __controller different statistics period values (in (ms))__ |
| `java_opts`                            | array of strings  | java options parameters (we use this usually to define java VM memory and garbage collector configuration) |
| `plots`                                | array of plot objects  | configurations for plots to be produced after the test |

The array-valued configuration keys shown in bold are the test dimensions of the
test scenario. The stress test will be repeated over all possible combinations
of their values.

The most important configuration keys are 
- `mininet_size`: defines the total number of switches in the network 
  (controlls switch scalability).
- `mininet_group_size`: defines the batch size of switches to be started
- `mininet_group_delay_ms`: defines the delay between batches of switches

With the parameters of `mininet_group_size` and `mininet_group_delay_ms` we can 
gradually start a topology of switches and not start them all in once 
(actually this is the case where `mininet_group_delay_ms`=0)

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
| `bootup_time_secs`                     | number            | __Topology Bootup Time. This is the time interval (in seconds) between the start of topology elements until the controller topology discovery from datastore.__  |
| `discovered_switches`                  | number            | __The number of discovered switches from controller__  |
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

The result key in bold (`bootup_time_secs`) is the main performance
metric produced by this test scenario. Another important parameter is 
`discovered_switches`. In success test cases the value of this result key 
must be the same with `mininet_size`.

## Sample experimental results

Sample experimental results for this test are shown below

![](images/sample_results/switch_scalability_idle_mininet_switches/bootuptime_lithium_sb_idle_scalability_mininet.png)


