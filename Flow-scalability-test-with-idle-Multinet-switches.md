## Test description

This is a flow scalability test, with NorthBound clients (apps) installing
flows on the switches of a Multinet topology. With this test one can investigate
both capacity and timing aspects of flows installation via the controller NB
(RESTCONF) interface. Specifically, the targets metrics that can be explored
are:
- maximum number of flows the controller can handle from the NB interface
- time required to install a certain number of flows (or alternatively, the flow installation throughput)

This test uses the [NorthBound flow generator](https://github.com/intracom-telecom-sdn/nstat/wiki/NorthBound-flow-generator) to create flows in a scalable and configurable manner
(number of flows, delay between flow creation). To emulate conditions of
an ever increasing stressing towards the controller NB interface, the
generator issues flows concurrently from multiple worker threads, which
mimic real-world NorthBound clients. The number of these workers is also
configurable.

The flows are being written to the controller configuration DataStore
via its NB (RESTCONF) interface, and then forwarded to an underlying
OpenFlow switch topology as flow modifications. The test verifies the
success or failure of flow operations via the controller's operational DataStore.

![](images/sample_results/flow_scalability_idle_mininet_switches/flow_scalability_idle_mininet_switches.png)

The supported types of flow operations are flow additions and flow
deletions. Flow additions are always performed, while deletions are performed
optionally (`flow_delete_flag` configuration key is set to `true`, see section
[Configuration keys](https://github.com/intracom-telecom-sdn/nstat/wiki/Flow-scalability-test-with-idle-Multinet-switches#configuration-keys)
 for more details.).

For the of the network topology on which the flow operations will be
performed, [multinet](https://github.com/intracom-telecom-sdn/multinet) is used.

## Usage

A flow scalability test can be started by specifying the following
options in NSTAT command line:

- `--test=nb_active_scalability_multinet`
- `--nb-generator-base-dir=<NorthBound flow generator base dir>`
- `--sb-generator-base-dir=<Multinet base dir>`

Under the `stress_test/sample_test_confs/` directory, the JSON files ending in
`_nb_active_scalability_multinet` can be handled as template configuration files
for this kind of test scenario. You can specify them to the `--json-config`
option to run a sample test. For larger-scale stress tests, have a look at the
corresponding files under the `stress_test/stress_test_confs/` directory.

### Nodes deployment

*  Follow instructions of [installation wiki](https://github.com/intracom-telecom-sdn/nstat/wiki/Installation)
   up to step 3.
*  Edit file <NSTAT base dir>/vagrant/packaged_multi/Vagrantfile, and remove
   comments from the following section:

   ```rb
   # VMs setup for sample Multinet tests
   nstat_node_names = ['mn01', 'mn02', 'mn03', 'ndcntrlr', 'ndnstat']
   nstat_node_vm_ram_arr = [2048, 2048, 2048, 16384, 2048]
   nstat_node_vm_cpu_arr = [1, 1, 1, 4, 1]
   ```

   comment out all other sections:

   ```rb
   # VMs setup for sample MT-Cbench tests
   #nstat_node_names = ['ndnstat', 'ndcntrlr', 'ndcbench']
   #nstat_node_vm_ram_arr = [2048, 16384, 2048]
   #nstat_node_vm_cpu_arr = [1, 4, 1]

   # VMs setup for non multinet tests
   #nstat_node_names = ['mn01']
   #nstat_node_vm_ram_arr = [4096] # in MB
   #nstat_node_vm_cpu_arr = [2] # number of CPUs
   # VMs setup for multinet tests
   #nstat_node_names = ['mn01', 'mn02', 'mn03', 'mn04', 'mn05', 'mn06', 'mn07', 'mn08', 'mn09', 'mn10', 'mn11', 'mn12', 'mn13', 'mn14', 'mn15', 'mn16']
   #nstat_node_vm_ram_arr = [4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096]
   #nstat_node_vm_cp
   ```
*  cd into path <NSTAT base dir>/vagrant/packaged_multi

   ```bash
   cd <NSTAT base dir>/vagrant/packaged_multi
   ```

   and run command:

   ```bash
   vagrant up
   ```

#### Change the test configuration file

The IP addresses of all deployed VMs and the credentials to open SSH
connections, must be configured in the json configuration file of the sample
test we want to run. This action must be done in nstat_node.

*  SSH into nstat_node

   ```bash
   ssh vagrant@192.168.100.24
   ```

   the password to connect is vagrant.
*  Edit json file /home/vagrant/nstat/stress_test/sample_test_confs/lithium_sr3/lithium_nb_active_scalability_multinet.json
   and change the following lines changing IP addresses and SSH credentials:

   ```json
   "nstat_node_spec":"/nstat/vagrant/node_nstat/Vagrantfile",
   "nstat_host_ip":"127.0.0.1",
   "nstat_node_ip":"192.168.100.24",
   "nstat_node_ssh_port":"22",
   "nstat_node_username":"vagrant",
   "nstat_node_password":"vagrant",

   "controller_node_spec":"/nstat/vagrant/node_controller/Vagrantfile",
   "controller_host_ip":"127.0.0.1",
   "controller_node_ip":"192.168.100.23",
   "controller_node_ssh_port":"22",
   "controller_node_username":"vagrant",
   "controller_node_password":"vagrant",

   "topology_node_spec":"/nstat/vagrant/node_cbench/Vagrantfile",
   "topology_host_ip":"127.0.0.1",
   "topology_node_ip":"192.168.100.20",
   "topology_node_ssh_port":"22",
   "topology_node_username":"vagrant",
   "topology_node_password":"vagrant",

   "nb_generator_node_spec":"/nstat/vagrant/node_nb_generator/Vagrantfile",
   "nb_generator_run_handler":"./run_handler.py",
   "nb_generator_host_ip":"127.0.0.1",
   "nb_generator_node_ip":"192.168.100.24",
   "nb_generator_node_ssh_port":"22",
   "nb_generator_node_username":"vagrant",
   "nb_generator_node_password":"vagrant",
   ```

From the configuration of this test we see that we run the Northbound traffic
generator on the same node with the main NSTAT, the nstat_node. This is just
an example of how many different deployments we can do.

#### Run the test

In order to run the test

*  cd into /home/vagrant/nstat

   ```bash
   cd /home/vagrant/nstat
   ```
*  Execute the following command

   ```bash
   export CONFIG_FILENAME="lithium_nb_active_scalability_multinet"
   export WORKSPACE='/home/vagrant/nstat'
   export PYTHONPATH=$WORKSPACE
   export OUTPUT_FILENAME=$CONFIG_FILENAME
   export RESULTS_DIR=results_"$CONFIG_FILENAME"

   python3.4 ./stress_test/nstat_orchestrator.py \
       --test="nb_active_scalability_multinet" \
       --ctrl-base-dir=$WORKSPACE/controllers/odl_lithium_sr3_pb/ \
       --sb-generator-base-dir=$WORKSPACE/emulators/multinet/ \
       --nb-generator-base-dir=$WORKSPACE/emulators/nb_generator/ \
       --json-config=$WORKSPACE/stress_test/sample_test_confs/lithium_sr3/$CONFIG_FILENAME".json" \
       --json-output=$WORKSPACE/$OUTPUT_FILENAME"_results.json" \
       --html-report=$WORKSPACE/report.html \
       --output-dir=$WORKSPACE/$RESULTS_DIR/
```
*  Inspect results under the path /home/vagrant/nstat/results_lithium_nb_active_scalability_multinet

### Inspect results
Once test execution is over, inspect the results under

```bash
/home/vagrant/nstat/results_lithium_nb_active_scalability_multinet
```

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
| `topology_node_spec`                    | string                   | Vagrant provisioning script for Multinet VM |
| `topology_host_ip`                      | string                   | IP Address of the Host machine where the Multinet VM will be created |
| `topology_node_ip`                      | string                   | IP Address of the Multinet VM |
| `topology_node_ssh_port`                | string                   | The ssh port of the Multinet VM |
| `topology_node_username`                | string                   | username for ssh login in the Multinet VM |
| `topology_node_password`                | string                   | password for ssh login in the Multinet VM |
| `nb_generator_node_spec`                | string                   | Vagrant provisioning script for Northbound traffic generator VM |
| `nb_generator_run_handler`              | string                   | executable for starting Northbound traffic generator (relative to `--nb-generator-base-dir` command line parameter) |
| `nb_generator_host_ip`                  | string                   | IP Address of the Host machine where the Northbound traffic generator VM will be created |
| `nb_generator_node_ip`                  | string                   | IP Address of the Northbound traffic generator VM |
| `nb_generator_node_ssh_port`            | string                   | the ssh port of the Northbound traffic generator VM |
| `nb_generator_node_username`            | string                   | username for ssh login in the Northbound traffic generator VM |
| `nb_generator_node_password`            | string                   | password for ssh login in the Northbound traffic generator VM |
| `nb_generator_cpu_shares`               | number                   | the percentage of CPU resources of the physical machine to be assigned to the Northbound generator process [CPU Shares](https://github.com/intracom-telecom-sdn/nstat/wiki/Capping-controller-and-emulator-CPU-resources-in-collocated-tests) |
| `controller_build_handler`              | string                   | executable for building controller (relative to `--ctrl-base-dir` command line parameter) |
| `controller_start_handler`              | string                   | executable for starting controller (relative to `--ctrl-base-dir` command line parameter) |
| `controller_stop_handler`               | string                   | executable for stopping controller (relative to `--ctrl-base-dir` command line parameter) |
| `controller_status_handler`             | string                   | executable for querying controller status (relative to `--ctrl-base-dir` command line parameter) |
| `controller_clean_handler`              | string                   | executable for cleaning up controller directory (relative to `--ctrl-base-dir` command line parameter) |
| `controller_statistics_handler`         | string                   | executable for changing the period that the controller collects topology statistics (relative to `--ctrl-base-dir` command line parameter) |
| `controller_persistent_handler`         | string                   | disables persistence of controller. This can be acchieved by adding the attribute `persistent=false` in file `<controller_base_dir>/etc/org.opendaylight.controller.cluster.datastore.cfg` |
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
| `controller_cpu_shares`                 | number                   | the percentage of CPU resources of the physical machine to be assigned to the controller process [CPU Shares](https://github.com/intracom-telecom-sdn/nstat/wiki/Capping-controller-and-emulator-CPU-resources-in-collocated-tests) |
| `topology_rest_server_boot`             | string                   | executable that boots up a Multinet server at a remote Multinet VM (relative to `--sb-generator-base-dir` command line parameter)|
| `topology_stop_switches_handler`        | string                   | executable that stops a Multinet topology |
| `topology_get_switches_handler`         | string                   | executable that retrieves the number of booted switches from the Multinet server (relative to `--sb-generator-base-dir` command line parameter) |
| `topology_start_topo_handler`           | string                   | executable that stops a Multinet topology (relative to `--sb-generator-base-dir` command line parameter) |
| `topology_init_topo_handler`            | string                   | executable that initializes a Multinet topology (relative to `--sb-generator-base-dir` command line parameter) |
| `topology_server_rest_port`             | number                   | the port that Multinet server will listen to |
| `topology_size`                         | array of numbers         | __number of Multinet switches__ |
| `topology_topology_type`                | array of strings         | __type of Multinet topology {RingTopo, LinearTopo, DisconnectedTopo}__ |
| `topology_hosts_per_switch`             | array of numbers         | __number of Multinet hosts per switch__ |
| `topology_group_size`                   | array of numbers         | __size of a group of switches__  |
| `topology_group_delay_ms`               | array of numbers         | __delay between different switches groups (in milliseconds)__ |
| `multinet_clean_handler`                | string                   | executable that cleans up locally Multinet files cloned from Multinet repository. The root path of this executable, is defined by `--sb-generator-base-dir` command line parameter |
| `multinet_build_handler`                | string                   | executable that clones locally Multinet files from Multinet repository. The root path of this executable, is defined by `--sb-generator-base-dir` command line parameter |
| `multinet_worker_ip_list`               | array of strings         | a list of all IP addresses of worker nodes |
| `multinet_worker_port_list`             | array of numbers         | a list of port numbers of all REST servers on worker nodes |
| `multinet_switch_type`                  | string                   | the type of software switch, that will be used from our Multinet topology |
| `flow_workers`                          | array of numbers         | __number of worker threads that will issue simultaneous flow operations__ |
| `total_flows`                           | array of numbers         | __total flows that will be added to the network__ |
| `flow_operations_delay_ms`              | array of numbers         | __delay between flow operations issued by workers__|
| `flow_delete_flags`                     | boolean                  | if true workers will also perform the corresponding flow deletions and measure the deletion time |
| `java_opts`                             | array of strings         | options for the JVM |
| `plots`                                 | array of plot objects    | configurations for plots to be produced after the test |

The array-valued configuration keys shown in bold are the test dimensions of the
test scenario. The stress test will be repeated over all possible combinations
of their values.

The most important configuration keys are
- `total_flows`: defines the total number of flow operations that will be
   issued as RESTCONF calls from the NorthBound interface
- `flow_workers`: defines the number of worker threads that will concurrently issue RESTCONF calls
- `flow_operations_delay_ms`: the delay (in ms) between RESTCONF calls

The values of `flow_workers` and `flow_operations_delay_ms` define how aggressive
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
| `add_controller_time`             | number            | __time in seconds for all rest requests to be sent and their response to be received__ |
| `add_controller_rate`             | number            | __number of flows divided by the add_controller_time [Flows/s]__ |
| `end_to_end_installation_time`    | number            | __time in seconds from the first flow installation request until all flows have been installed and become visible in the controller's operational datastore__ |
| `end_to_end_installation_rate`    | number            | __number of flows divided by the end_to_end_installation_time [Flows/s]__ |
| `delete_flows_transmission_time`  | number            | total transmission time in seconds of rest call for flow deletions |
| `delete_flows_time`               | number            | __time in seconds needed to delete total_flows. If it is 0 then deletion_flag was false__ |
| `nb_generator_cpu_shares`         | number            | the percentage of CPU resources of the physical machine, allocated to the Northbound generator process |
| `flow_operation_delay_ms`         | number            | delay between flow operations (in (ms)) |
| `flow_workers`                    | number            | number of worker threads issuing simultaneously flow operations|
| `flow_delete_flag`                | boolean           | flag that will indicate whether or not to delete flows nad measure the deletion time|
| `multinet_size`                   | number            | number of Multinet switches connected to the controller |
| `multinet_worker_topo_size`       | number            | number of switches created within a single worker node |
| `multinet_topology_type`          | string            | Multinet network topology {ring, linear, disconnected, mesh} |
| `multinet_hosts_per_switch`       | number            | number of Multinet hosts per switch |
| `multinet_group_size`             | number            | size of a group of switches |
| `multinet_group_delay_ms`         | number            | delay between different switches groups (in (ms)) |
| `controller_node_ip`              | string            | controller IP address where OF switches were  connected |
| `controller_port`                 | number            | controller port number where OF switches should connect |
| `controller_vm_size`              | number            | controller virtual machine size |
| `controller_java_xopts`           | array of strings  | controller Java optimization flags (`-X`)      |
| `free_memory_bytes`               | number            | system free memory in bytes                    |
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

The result keys in bold (`end_to_end_installation_time` and `delete_flows_time`) are the main performance
metrics produced by this test scenario.

## Sample experimental results

![](images/sample_results/flow_scalability_idle_mininet_switches/addition_time_lithium_nb_active_scalability_mininet.png)

