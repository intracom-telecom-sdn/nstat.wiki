#  Flow scalability test with idle Mininet switches

## Test description

Northbound tests investigate how OpenDaylight performs under heavy traffic on
its **northbound** interface.

These series of tests is called
*  northbound: In this test we send RESTCONF calls on the NorthBound
   controller's interface and measure its capacity to serve these calls
*  active: As we send traffic to the controller and we expect processing on this traffic
*  scalability: We gradually have bigger number of RESTCONF calls or a
   more aggressive transmissions of Restconf calls

![](images/sample_results/flow_scalability_idle_mininet_switches/flow_scalability_idle_mininet_switches.png)


In the context of OpenDaylight, northbound traffic is
translated in RESTCONF calls, that (in this test-case) triggers flow
modifications on connected OpenFlow enabled software switches on controller's southbound
interface. The performed type of flow modifications are flow additions and flow
deletions. Flow additions are always performed, yet deletions of flows are
performed only if this is defined in the `*.json` test configuration file
(`flow_delete_flag` is set: true). Fundamental metric measured in this series of
tests, is the time it takes the controller to perform the aforementioned
operations.

For the creation of the network, on which the flow additions and flow deletions
operators will performed, we make use of a custom Mininet based topology
generator, [`Mininet custom topologies`](https://github.com/intracom-telecom-sdn/nstat/wiki/Mininet-custom-topologies).

In order to achieve an efficient execution of flow operations, the maximum
capacity of controller's northbound interface must be utilized. To make this
possible, simultaneous RESTCONF calls are performed.

The implementation selected to cover the above requirement, is the
Master-Worker paradigm. In this case, a thread named `flow_master_thread`
and a pool of threads named `flow_worker_threads` are available. The pool of
`flow_worker_threads` work in parallel, making flow operations on the
northbound interface of the controller. This pool of `flow_worker_threads` is
created, controlled and terminated by the `flow_master_thread`. The
`flow_master_thread` accepts arguments, coming from the `*.json` test
configuration file, which defines:
  * ```#flow_workers```: the size of `flow_worker_thread` pool
  * ```#total_flows```: the total addition flow operations that will be send
  to the controller's northbound interface.
  * ```#flow_operations_delay_ms```: the delay between those operations.
  * ```flow_delete_flag```: if there are going to be equivalent delete flow
  operations (equal to the addition flow operations performed at the previous
  step).

Further details on the aforementioned  **configuration keys** are presented
below, in the [Configuration keys](https://github.com/intracom-telecom-sdn/nstat/wiki/Flow-scalability-test-with-idle-Mininet-switches#configuration-keys) section.

# Usage

A NorthBound active scalability test with Mininet switches can be started by
specifying the following options in NSTAT command line:

- `--test=nb_active_scalability_mininet`
- `--nb-generator-base-dir=<Northbound traffic generator dir>`
- `--sb-generator-base-dir=<Mininet dir>`

In this test we make use of a Northbound multithreaded traffic generator.

Under the `stress_test/sample_test_confs/` directory, the JSON files ending in
`_nb_active_scalability_mininet` can be handled as template configuration files
for this kind of test scenario. You can specify them to the `--json-config` option to run
a sample test. For larger-scale stress tests, have a look at the corresponding
files under the `stress_test/stress_test_confs/` directory.

## Configuration keys

The configuration keys that must be specified in the JSON configuration file are:

| config key                              | type                     | description                                      |
|:----------------------------------------|:-------------------------|:--------------------------------------------------|
| `nstat_node_spec`                       | string                   | Vagrant provisioning script for NSTAT VM |
| `nstat_host_ip`                         | string                   | IP Address of the Host machine where the NSTAT VM will be created |
| `nstat_node_ip`                         | string                   | IP Address of the NSTAT VM |
| `nstat_node_ssh_port`                   | string                   | the ssh port of the NSTAT VM |
| `nstat_node_username`                   | string                   | username for ssh login in the NSTAT VM |
| `nstat_node_password`                   | string                   | password for ssh login in the NSTAT VM |
| `controller_node_spec`                  | string                   | Vagrant provisioning script for Controller VM |
| `controller_host_ip`                    | string                   | IP Address of the Host machine where the Controller VM will be created |
| `controller_node_ip`                    | string                   | IP Address of the Controller VM |
| `controller_node_ssh_port`              | string                   | The ssh port of the Controller VM |
| `controller_node_username`              | string                   | Username for ssh login in the Controller VM |
| `controller_node_password`              | string                   | Password for ssh login in the Controller VM |
| `mininet_node_spec`                     | string                   | Vagrant provisioning script for Mininet VM |
| `mininet_host_ip`                       | string                   | IP Address of the Host machine where the Mininet VM will be created |
| `mininet_node_ip`                       | string                   | IP Address of the Mininet VM |
| `mininet_node_ssh_port`                 | string                   | The ssh port of the Mininet VM |
| `mininet_node_username`                 | string                   | username for ssh login in the Mininet VM |
| `mininet_node_password`                 | string                   | password for ssh login in the Mininet VM |
| `nb_generator_node_spec`                | string                   | Vagrant provisioning script for Northbound traffic generator VM |
| `nb_generator_run_handler`              | string                   | executable for starting Northbound traffic generator (relative to `--nb-generator-base-dir` command line parameter) |
| `nb_generator_host_ip`                  | string                   | IP Address of the Host machine where the Northbound traffic generator VM will be created |
| `nb_generator_node_ip`                  | string                   | IP Address of the Northbound traffic generator VM |
| `nb_generator_node_ssh_port`            | string                   | the ssh port of the Northbound traffic generator VM |
| `nb_generator_node_username`            | string                   | username for ssh login in the Northbound traffic generator VM |
| `nb_generator_node_password`            | string                   | password for ssh login in the Northbound traffic generator VM |
| `nb_generator_cpu_shares`               | number                   | the persentage of CPU resurces of the physical machine to be assigned to the Northbound generator process [CPU Shares](https://github.com/intracom-telecom-sdn/nstat/wiki/CPU-shares) |
| `controller_build_handler`              | string                   | executable for building controller (relative to `--ctrl-base-dir` command line parameter) |
| `controller_start_handler`              | string                   | executable for starting controller (relative to `--ctrl-base-dir` command line parameter) |
| `controller_stop_handler`               | string                   | executable for stopping controller (relative to `--ctrl-base-dir` command line parameter) |
| `controller_status_handler`             | string                   | executable for querying controller status (relative to `--ctrl-base-dir` command line parameter) |
| `controller_clean_handler`              | string                   | executable for cleaning up controller directory (relative to `--ctrl-base-dir` command line parameter) |
| `controller_statistics_handler`         | string                   | executable for changing the period that the controller collects topology statistics (relative to `--ctrl-base-dir` command line parameter) |
| `controller_logs_dir`                   | string                   | controllers logs directory (relative to `--ctrl-base-dir` command line parameter) |
| `controller_rebuild`                    | boolean                  | whether to build controller during test initialization |
| `controller_cleanup`                    | boolean                  | whether to cleanup controller after test completion |
| `controller_name`                       | string                   | descriptive name for controller |
| `controller_restart`                    | boolean                  | whether to restart controller in every iteration of the test |
| `controller_port`                       | number                   | controller port number where OF switches should connect |
| `controller_restconf_port`              | number                   | controller RESTCONF port number |
| `controller_restconf_user`              | string                   | controller RESTCONF user name |
| `controller_restconf_password`          | string                   | controller RESTCONF password |
| `controller_statistics_period_ms`       | array of numbers         | __controller different statistics period values (in (ms))__ |
| `controller_cpu_shares`                 | number                   | the persentage of CPU resurces of the physical machine to be assigned to the controller process [CPU Shares](https://github.com/intracom-telecom-sdn/nstat/wiki/CPU-shares) |
| `mininet_rest_server_boot`              | string                   | executable that boots up a Mininet server at a remote Mininet VM (relative to `--sb-generator-base-dir` command line parameter)|
| `mininet_stop_switches_handler`         | string                   | executable that stops a Mininet topology |
| `minininet_get_switches_handler`        | string                   | executable that retrieves the number of booted switches from the mininet server (relative to `--sb-generator-base-dir` command line parameter) |
| `mininet_start_topo_handler`            | string                   | executable that stops a Mininet topology (relative to `--sb-generator-base-dir` command line parameter) |
| `mininet_init_topo_handler`             | string                   | executable that initializes a Mininet topology (relative to `--sb-generator-base-dir` command line parameter) |
| `minininet_server_rest_port`            | number                   | the port that Mininet server will listen to |
| `mininet_size`                          | array of numbers         | __number of Mininet switches__ |
| `mininet_topology_type`                 | array of strings         | __type of Mininet topology {RingTopo, LinearTopo, DisconnectedTopo}__ |
| `mininet_hosts_per_switch`              | array of numbers         | __number of Mininet hosts per switch__ |
| `mininet_group_size`                    | array of numbers         | __size of a group of switches__  |
| `mininet_group_delay_ms`                | array of numbers         | __delay between different switches groups (in milliseconds)__ |
| `flow_workers`                          | array of numbers         | __number of worker threads that will issue flow operations__ |
| `total_flows`                           | array of numbers         | __total flows that will be added to the network__ |
| `flow_operations_delay_ms`              | array of numbers         | __delay between flow operations issued by workers__|
| `flow_delete_flags`                     | boolean                  | __if true workers will also perform flow deletions and measure the deletion time__ |
| `java_opts`                             | array of strings         | __java options parameters (we use this usually to define java VM memory and garbage collector configuration)__ |
| `plots`                                 | array of plot objects    | configurations for plots to be produced after the test |

The array-valued configuration keys shown in bold are the test dimensions of the
test scenario. The stress test will be repeated over all possible combinations
of their values.

The most important configuration keys are
- `total_flows`: defines the total number of flow operations that will be
   send as RESTCONF calls from the NorthBound interface.
- `flow_workers`: defines the number of threads that will parallel send RESTCONF calls
- `flow_operations_delay_ms`: the delay (in ms) between RESTCONF calls

The values of `flow_workers` and `flow_operations_delay_ms` defines how aggressive
the transmission rate of RESTCONF calls will be.

### Plot configuration

See the [plotting](https://github.com/intracom-telecom-sdn/nstat/wiki/plotting)
page.

## Result keys

The result keys produced by this kind of test scenario and which can be used
subsequently to generate custom plots, are the following:

| Result key                        | type              | description                                      |
|:----------------------------------|:------------------|:--------------------------------------------------|
| `global_sample_id`                | number            | unique (serial) ID for this sample             |
| `timestamp`                       | number            | unique timestamp for this sample               |
| `date`                            | string            | date this sample was taken                     |
| `total_flows`                     | number            | number of total flows intended to be added/deleted in DS |
| `failed_flow_operations`          | number            | number of total flow operations on controller's datastore that have failed. Success or failure is defined by the return REST status code, we get from a flow operation (addition or deleteon). |
| `add_flows_transmission_time`     | number            | total transmission time in seconds of rest call for flow additions |
| `add_flows_time`                  | number            | __time in seconds needed to add total_flows__ |
| `delete_flows_transmission_time`  | number            | total transmission time in seconds of rest call for flow deletions |
| `delete_flows_time`               | number            | __time in seconds needed to delete total_flows. If it is 0 then deletion_flag was false__ |
| `nb_generator_cpu_shares`         | number            | the percentage of CPU resources of the physical machine, allocated to the Northbound generator process |
| `flow_operation_delay_ms`         | number            | delay between flow operations (in (ms)) |
| `flow_workers`                    | number            | number of worker threads issuing simultaneously flow operations|
| `flow_delete_flag`                | boolean           | flag that will indicate whether or not to delete flows nad measure the deletion time|
| `mininet_size`                    | number            | number of Mininet switches connected to the controller |
| `mininet_topology_type`           | string            | the Mininet topology type we have created {RingTopo, LinearTopo, DisconnectedTopo} |
| `mininet_hosts_per_switch`        | number            | number of Mininet hosts per switch |
| `mininet_group_size`              | number            | size of a group of switches |
| `mininet_group_delay_ms`          | number            | delay between different switches groups (in (ms)) |
| `controller_ip`                   | string            | controller IP address where OF switches were  connected |
| `controller_port`                 | number            | controller port number where OF switches should connect |
| `controller_java_xopts`           | array of strings  | controller Java optimization flags (`-X`)      |
| `used_memory_bytes`               | number            | system used memory in bytes                    |
| `total_memory_bytes`              | number            | system total memory in bytes                   |
| `one_minute_load`                 | number            | one-minute average system load                 |
| `five_minute_load`                | number            | five-minute average system load                |
| `fifteen_minute_load`             | number            | fifteen-minute average system load             |
| `controller_cpu_shares`           | number            | the percentage of CPU resources of the physical machine, allocated to the controller process |
| `controller_cpu_system_time`      | number            | CPU system time for controller  |
| `controller_cpu_user_time`        | number            | CPU user time for controller  |
| `controller_num_threads`          | number            | number of controller threads measured when this sample was taken  |
| `controller_num_fds`              | number            | number of open file descriptors measured when this sample was taken  |
| `controller_statistics_period_ms` | number            | the interval (in (ms)) of the statistics period of the controller  |

The result key in bold (`add_flows_time` and `delete_flows_time`) are the main performance
metrics produced by this test scenario.

## Sample experimental results

![](images/sample_results/flow_scalability_idle_mininet_switches/addition_time_lithium_nb_active_scalability_mininet.png)


