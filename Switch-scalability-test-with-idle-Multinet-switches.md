## Test description

This is a switch scalability test with idle switches emulated using
[multinet](https://github.com/intracom-telecom-sdn/multinet). Multinet is a
mininet basis topology emulator, able to generate large topologies (order of magnitude ~10<sup>4</sup>), using clustering.
The switches are in idle mode, meaning that they do not initiate any traffic
to the controller.

The goal is to explore the maximum number of switches the
controller can sustain, and how a certain-sized topology should be connected to
the controller so that the latter can successfully discover it at the minimum
time.

In contrast to the
[switch scalability test with idle MT-Cbench switches](https://github.com/intracom-telecom-sdn/nstat/wiki/Switch-scalability-test-with-idle-MT-Cbench-switches)
 the emulated switches can be arranged in a disconnected, linear, mesh, ring
 topology type allowing in this sense for more complex topology types. This
 feature, along with the extended protocol support (OF1.3), constitute a more
 realistic switch emulator compared to MT-Cbench.

![](images/sample_results/switch_scalability_idle_mininet_switches/sb_idle_scalability_mininet.png)

## Usage

A switch scalability test using Multinet topology emulator with
__idle switches__, can be started by specifying the following options in NSTAT
command line:

- `--test=sb_idle_scalability_multinet`

Under the `stress_test/sample_test_confs/` directory, the JSON files ending in
`_sb_idle_scalability_multinet` can be handled as template configuration files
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

### Edit json test configuration file

The IP addresses of all deployed VMs and the credentials to open SSH
connections, must be configured in the json configuration file of the sample
test we want to run. This action must be done in nstat_node.

*  SSH into nstat_node

   ```bash
   ssh vagrant@192.168.100.24
   ```

   ```bash
   password:vagrant
   ```
*  Edit json file ```/home/vagrant/nstat/stress_test/sample_test_confs/lithium_sr3/lithium_sb_idle_scalability_multinet.json```
   and change the following lines regarding IP addresses and SSH credentials:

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
   ```

   Change the IP address list and the port list of REST interface of Multinet workers

   ```json
   "multinet_worker_ip_list":["192.168.100.20", "192.168.100.21", "192.168.100.22"],
   "multinet_worker_port_list":[3333, 3333, 3333],
   ```

   in this setup the Multinet Master node is a Worker too.

### Run the test

In order to run the test

*  cd into /home/vagrant/nstat

   ```bash
   cd /home/vagrant/nstat
   ```
*  Execute the following command

   ```bash
   export CONFIG_FILENAME="lithium_sb_idle_scalability_multinet"
   export WORKSPACE='/home/vagrant/nstat'
   export PYTHONPATH=$WORKSPACE
   export OUTPUT_FILENAME=$CONFIG_FILENAME
   export RESULTS_DIR=results_"$CONFIG_FILENAME"

   python3.4 ./stress_test/nstat_orchestrator.py \
       --test="sb_idle_scalability_multinet" \
       --ctrl-base-dir=$WORKSPACE/controllers/odl_lithium_sr3_pb/ \
       --sb-generator-base-dir=$WORKSPACE/emulators/multinet/ \
       --json-config=$WORKSPACE/stress_test/sample_test_confs/lithium_sr3/$CONFIG_FILENAME".json" \
       --json-output=$WORKSPACE/$OUTPUT_FILENAME"_results.json" \
       --html-report=$WORKSPACE/report.html \
       --output-dir=$WORKSPACE/$RESULTS_DIR/
   ```
### Inspect results

Once test execution is over, inspect the results under

```bash
/home/vagrant/nstat/results_lithium_sb_idle_scalability_multinet
```

## Configuration keys

The configuration keys that must be specified in the JSON configuration file are:

| config key                              | type                     | description                                       |
|:----------------------------------------|:-------------------------|:--------------------------------------------------|
| `nstat_node_spec`                       | string                   | Vagrant provisioning script for NSTAT Host machine. This configuration key currently is not in use and is reserved for future releases of NSTAT. |
| `nstat_host_ip`                         | string                   | IP Address of the NSTAT Host machine. This configuration key currently is not in use and is reserved for future releases of NSTAT. |
| `nstat_node_ip`                         | string                   | IP Address of the NSTAT node |
| `nstat_node_ssh_port`                   | string                   | the ssh port of the NSTAT node |
| `nstat_node_username`                   | string                   | username for ssh login in the NSTAT node |
| `nstat_node_password`                   | string                   | password for ssh login in the NSTAT node |
| `controller_node_spec`                  | string                   | Vagrant provisioning script for Controller VM. This configuration key currently is not in use and is reserved for future releases of NSTAT. |
| `controller_host_ip`                    | string                   | IP Address of the Host machine where the Controller VM will be created. This configuration key currently is not in use and is reserved for future releases of NSTAT. |
| `controller_node_ip`                    | string                   | IP Address of the Controller node |
| `controller_node_ssh_port`              | string                   | The ssh port of the Controller node |
| `controller_node_username`              | string                   | Username for ssh login in the Controller node |
| `controller_node_password`              | string                   | Password for ssh login in the Controller node |
| `topology_node_spec`                    | string                   | Vagrant provisioning script for Multinet VM |
| `topology_host_ip`                      | string                   | IP Address of the Multinet Host machine. This configuration key currently is not in use and is reserved for future releases of NSTAT. |
| `topology_node_ip`                      | string                   | IP Address of the Multinet node. Based on the [multinet](https://github.com/intracom-telecom-sdn/multinet) documentation, this is the IP address of the Multinet master node. This configuration key currently is not in use and is reserved for future releases of NSTAT. |
| `topology_node_ssh_port`                | string                   | The ssh port of the Multinet node |
| `topology_node_username`                | string                   | username for ssh login in the Multinet node |
| `topology_node_password`                | string                   | password for ssh login in the Multinet node |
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
| `topology_rest_server_boot`             | string                   | executable that boots up all REST servers on Multinet master and workers nodes. The root path of this executable, is defined by `--sb-generator-base-dir` command line parameter |
| `topology_rest_server_stop`             | string                   | executable that stop's all REST servers initiated by Multinet on master and workers nodes. The root path of this executable, is defined by `--sb-generator-base-dir` command line parameter |
| `topology_server_rest_port`             | number                   | the port that Multinet server will listen to |
| `topology_init_handler`                 | string                   | executable that initializes a Multinet topology. The root path of this executable, is defined by `--sb-generator-base-dir` command line parameter |
| `topology_start_switches_handler`       | string                   | executable that stops a Multinet topology. The root path of this executable, is defined by `--sb-generator-base-dir` command line parameter |
| `topology_stop_switches_handler`        | string                   | executable that stops a Multinet topology. The root path of this executable, is defined by `--sb-generator-base-dir` command line parameter |
| `topology_get_switches_handler`         | string                   | executable that retrieves the number of booted switches in a Multinet topology. The root path of this executable, is defined by `--sb-generator-base-dir` command line parameter |
| `topology_size`                         | array of numbers         | __number of Multinet switches per Worker. Total switches is equal to topology_size * number_of_workers__ |
| `topology_type`                         | array of strings         | __type of Multinet topology {RingTopo, LinearTopo, DisconnectedTopo}__ |
| `topology_hosts_per_switch`             | array of numbers         | __number of Multinet hosts per switch__ |
| `topology_group_size`                   | array of numbers         | __size of a group of switches__  |
| `topology_group_delay_ms`               | array of numbers         | __delay between different switches groups (in milliseconds)__ |
| `multinet_clean_handler`                | string                   | executable that cleans up locally Multinet files cloned from Multinet repository. The root path of this executable, is defined by `--sb-generator-base-dir` command line parameter |
| `multinet_build_handler`                | string                   | executable that clones locally Multinet files from Multinet repository. The root path of this executable, is defined by `--sb-generator-base-dir` command line parameter |
| `multinet_worker_ip_list`               | array of strings         | a list of all IP addresses of worker nodes |
| `multinet_worker_port_list`             | array of numbers         | a list of port numbers of all REST servers on worker nodes |
| `multinet_switch_type`                  | string                   | the type of software switch, that will be used from our Multinet topology |
| `java_opts`                             | array of strings         | java options parameters (we use this usually to define java VM memory and garbage collector configuration) |
| `plots`                                 | array of plot objects    | configurations for plots to be produced after the test |

** All IP addresses described for the configuration keys in the previous table,
 must be in the same subnet. Also all the ssh users must be able to execute
 commands in privileged mode passwordless.**

The array-valued configuration keys shown in bold are the test dimensions of the
test scenario. The stress test will be repeated over all possible combinations
of their values.

The most important configuration keys, which affect the stressing level on the
controller, are:
- `topology_size`: defines the total number of switches in the network
  (controls switch scalability).
- `topology_group_size`: defines the batch size of switches to be started
- `topology_group_delay_ms`: defines the delay between batches of switches

With the parameters of `topology_group_size` and `topology_group_delay_ms` we can
gradually start a topology of switches and not start them all in once
(actually this is the case where `topology_group_delay_ms`=0)

### Plot configuration

See the [plotting](https://github.com/intracom-telecom-sdn/nstat/wiki/plotting)
page.

## Result keys

The result keys produced by this kind of test scenario and which can be used
subsequently to generate custom plots, are the following:

| Result key                             | type              | description                                       |
|:---------------------------------------|:------------------|:--------------------------------------------------|
| `global_sample_id`                     | number            | unique (serial) ID for this sample                |
| `timestamp`                            | number            | unique timestamp for this sample                  |
| `date`                                 | string            | date this sample was taken                        |
| `discovered_switches_error_code`       | number            | identification of what went wrong during switch discovery (0 successful switch discovery, 201 maximum polling deadline was reached without any new switch discovery. This deadline resets to its initial value if new switches are discovered from the polling function) |
| `successful_bootup_time`               | number            | __has bootup times of successful test iterations. This is helper to make easy ploting of successful cases. For unsuccessful cases it has -1 value.__ |
| `bootup_time_secs`                     | number            | time in secs in order to discover switches. We can see the number of discovered switches in `discovered_switches` result key. |
| `max_discovered_switches`              | number            | the maximum number of discovered switches recorded in the controller datastore from the polling function. |
| `discovered_switches`                  | number            | the final number of recorded switches recorded from the polling function. If this number is 0 it means that the controller was collapsed before the topology is booted up. Polling function starts after topology bootup. The time we get for `bootup_time_secs` in this case is the sum of time it took for the topology to bootup plus the discovery deadline time. |
| `multinet_size`                        | number            | __number of Multinet switches connected to the controller__ |
| `multinet_worker_topo_size`            | number            | number of switches created within a single worker node |
| `multinet_workers`                     | number            | total number of worker nodes, deployed by Multinet      |
| `multinet_topology_type`               | string            | Multinet network topology type {ring, linear, disconnected, mesh} |
| `multinet_hosts_per_switch`            | number            | number of Multinet hosts per switch               |
| `multinet_group_size`                  | number            | size of a group of switches                       |
| `multinet_group_delay_ms`              | number            | delay between different switches groups (in (ms)) |
| `controller_node_ip`                   | string            | controller IP address where OF switches were  connected |
| `controller_port`                      | number            | controller port number where OF switches should connect |
| `controller_java_xopts`                | array of strings  | controller Java optimization flags (`-X`)      |
| `one_minute_load`                      | number            | one-minute average system load                 |
| `five_minute_load`                     | number            | five-minute average system load                |
| `fifteen_minute_load`                  | number            | fifteen-minute average system load             |
| `used_memory_bytes`                    | number            | system used memory in bytes                    |
| `total_memory_bytes`                   | number            | system total memory in bytes                   |
| `controller_cpu_shares`                | number            | the percentage of CPU resources of the physical machine, allocated to the controller process |
| `controller_cpu_system_time`           | number            | CPU system time for controller  |
| `controller_cpu_user_time`             | number            | CPU user time for controller  |
| `controller_num_threads`               | number            | number of controller threads measured when this sample was taken  |
| `controller_num_fds`                   | number            | number of open file descriptors measured when this sample was taken  |
| `controller_statistics_period_ms`      | number            | the interval (in (ms)) of the statistics period of the controller  |

The result key in bold (`successful_bootup_time`) is the main performance
metric produced by this test scenario. Another important parameter is
`multinet_size`. In cases of successful topology bootup the number of
`discovered_switches` is the same with `multinet_size`.

## Sample experimental results

Sample experimental results for this test are shown below

![](images/sample_results/switch_scalability_idle_mininet_switches/bootuptime_lithium_sb_idle_scalability_mininet.png)
