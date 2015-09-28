<style>
.markdown-body img {
    max-width: 800px;
    box-sizing: border-box;
    width: 100%;
    height: auto;
}
</style>


# Northbound active scalability tests with Mininet

## Test description

In Northbound tests we want to investigate how OpenDaylight performs under heavy load
of NB traffic. In the context of OpenDaylight NB traffic is translated in
RESTCONF calls, that (in our testcase) triggers flow modifications on connected network elements
connected on the Southbound controller interface. The type of flow modifications
we perform are flow additions and deletions. Flow additions are always performed,
yet deletions of flows are performed only if this is defined in the configuration
file of the test. More specifically through this testing procedure, we want to
investigate how the controller reacts under heavy flow operations, triggered from
its northbound interface. We measure the time it takes to the controller to perform
these operations.

Northbound active Mininet tests are implemented in `nb_active_mininet.py` and different
types of tests in this category can be selected from the option `--test` of the
main testing environment. The available types are the following.

* `nb_active_scalability_mininet`

To run a sample northbound active switch scalability test, we also have to define a
configuration file, using the command line option
`--json-config=stress_test/sample_test_confs/sb_idle/*_nb_active_scalability_mininet.json`
(we can use any json file with the suffix _nb_active_scalability_mininet.json). 
For more information about the other command line options see 
[usage](https://github.com/intracom-telecom-sdn/nstat/wiki/nstat).

These JSON files in `stress_test/sample_test_confs` folder contain
sample configurations for this family of tests. For larger-scale stress
tests, have a look at the corresponding files in the
`stress_test/stress_test_confs` folder.

For more detailed information, refer to the `Functionality` section.

## Functionality of `nb_active_scalability_mininet`

As described earlier in this test we measure performance of northbound
controller's interface, under heavy load of flow operations. We always have
operations of flow additions and depending on the configuration options of the
test, we may also have operations of flow deletions (if the `flow_delete_flag`
in the json configuration file has `true` value). These operations performed on
a topology of network elements (`OpenVSwitches`), that are idle. By this we
mean that topology network elements, do not initiate any OpenFlow traffic,
but rather respond to messages sent by the controller (bootup functions,
handshakes, statistics, etc.). Yet this test is described as active because we
actively triger the controller from its NB interface to perform flow operations
on the topology switches. The tool we use to create the testing topologies is a
REST server, capable of starting and managing topologies
[mininet_custom_topologies](https://github.com/intracom-telecom-sdn/nstat/wiki/mininet_custom_topologies), based on Mininet Low-level API ([Understanding the Mininet API](https://github.com/mininet/mininet/wiki/Introduction-to-Mininet#apilevels))
and `OpenVSwitch` as a network element.

In order to achieve an efficient execution of flow operations, we must utilize the
maximum capacity of controller's northbound interface and push
it to its limits. To make this possible, we perform simultaneous REST requests.
The implementation we have selected to cover the above requirement, is the
Master-worker paradigm. Specifically, there is a thread named `flow_master_thread`
and a pool of threads named `flow_worker_thread`. The pool of `flow_worker_threads`
works in parallel, making flow operations on the NB interface of
the controller and is created, controlled and terminated by
the `flow_master_thread`. The `flow_master_thread` will accept arguments,
coming from the json configuration file of the test, that define:
  * ```#flow_workers```: the size of `flow_worker_thread` pool
  * ```#total_flows```: the total addition flow operations that will be send
  to the NB interface of controller
  * ```#flow_operations_delay_ms```: the delay between those operations
  * ```flow_delete_flag```: if there are going to be the equivalent delete flow operations
  (equal to the addition flow operations that performed at the previous step).
Other dimensions that can have impact on the performance of the controller and they
are investigated in our testing scenarios are
  * ```#mininet_size```
  * ```#mininet_topology_type```
  * ```#controller_statistics_period_ms```

For more details on the meaning of these dimensions see the next section where
`Configuration keys` are described.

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
|----------------------------------------|-------------------|--------------------------------------------------|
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
| `controller_statistics_period_ms`      | array of numbers  | controller different statistics period values (in `ms`) |
| `controller_cpu_shares`                | number            | the percentage of total system cpus that should be allocated to controller |
| `minininet_boot_handler`               | string            | Executable that boots up a Mininet server at a remote Mininet VM |
| `mininet_stop_switches_handler`        | string            | executable that stops a Mininet topology |
| `minininet_get_switches_handler`       | string            | executable that retrieves the number of booted switches from the mininet server |
| `mininet_start_topo_handler`           | string            | executable that stops a Mininet topology |
| `mininet_init_topo_handler`            | string            | executable that initializes a Mininet topology |
| `minininet_server_rest_port`           | number            | the port that Mininet server will listen to |
| `mininet_ip`                           | string            | Mininet IP address. There shoud be a Mininet VM up and running at this IP |
| `mininet_ssh_port`                     | string            | ssh port of the Mininet vm|
| `mininet_username`                     | string            | Mininet VM username for ssh login. |
| `mininet_password`                     | string            | Mininet VM password for ssh login. |
| `mininet_size`                         | array of numbers  | number of Mininet switches |
| `mininet_topology_type`                | array of strings  | type of Mininet topology {RingTopo, LinearTopo, DisconnectedTopo} |
| `mininet_hosts_per_switch`             | array of numbers  | number of Mininet hosts per switch |
| `mininet_group_size`                   | array of numbers  | size of a group of switches  |
| `mininet_group_delay_ms`               | array of numbers  | delay between different switches groups (in milliseconds) |
| `flow_workers`                         | array of numbers  | number of worker threads that will issue flow operations |
| `total_flows`                          | array of numbers  | total flows that will be added to the network |
| `flow_operations_delay_ms`             | array of numbers  | delay between flow operations issued by workers|
| `flow_delete_flags`                    | boolean           | if true workers will also perform flow deletions and measure the deletion time|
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
|----------------------------------------|-------------------|--------------------------------------------------|
| `global_sample_id`                     | number            | unique (serial) ID for this sample             |
| `timestamp`                            | number            | unique timestamp for this sample               |
| `date`                                 | string            | date this sample was taken                     |
| `total_flows`                          | number            | number of total flows intended to be added/deleted in DS |
| `failed_flow_operations`               | number            | number of total flow operations on controller's datastore that have failed. Success or failure is defined by the return REST status code, we get from a flow operation (addition or deleteon). |
| `add_flows_time`                       | number            | time in seconds needed to add total_flows |
| `delete_flows_time`                    | number            | time in seconds needed to delete total_flows. If it is 0 then deletion_flag was false |
| `flow_operation_delay_ms`              | number            | delay between flow operations (in `ms`) |
| `flow_workers`                         | number            | number of worker threads issuing simultaneously flow operations|
| `flow_delete_flag`                     | boolean           | flag that will indicate whether or not to delete flows nad measure the deletion time|
| `mininet_size`                         | number            | number of Mininet switches connected to the controller |
| `mininet_topology_type`                | string            | the Mininet topology type we have created {RingTopo, LinearTopo, DisconnectedTopo} |
| `mininet_hosts_per_switch`             | number            | number of Mininet hosts per switch |
| `mininet_group_size`                   | number            | size of a group of switches |
| `mininet_group_delay_ms`               | number            | delay between different switches groups (in `ms`) |
| `controller_ip`                        | string            | controller IP address where OF switches were  connected |
| `controller_port`                      | number            | controller port number where OF switches should connect |
| `controller_java_xopts`                | array of strings  | controller Java optimization flags (`-X`)      |
| `used_memory_bytes`                    | number            | system used memory in bytes                    |
| `total_memory_bytes`                   | number            | system total memory in bytes                   |
| `one_minute_load`                      | number            | one-minute average system load                 |
| `five_minute_load`                     | number            | five-minute average system load                |
| `fifteen_minute_load`                  | number            | fifteen-minute average system load             |
| `controller_cpu_system_time`           | number            | CPU system time for controller  |
| `controller_cpu_user_time`             | number            | CPU user time for controller  |
| `controller_num_threads`               | number            | number of controller threads measured when this sample was taken  |
| `controller_num_fds`                   | number            | number of open file descriptors measured when this sample was taken  |
| `controller_statistics_period_ms`      | number            | the interval (in `ms`) of the statistics period of the controller  |



## Sample experimental results

| total added flows Vs time to add flows ['sec'] |
|------------------------------------------------|
| ![](images/sample_results/nb_active_scalability_mininet/addition_time_lithium_nb_active_scalability_mininet.png) |




