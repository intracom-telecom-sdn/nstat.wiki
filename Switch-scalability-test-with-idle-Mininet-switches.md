## Test description

This is a switch scalability test with switches emulated using Mininet.
The switches are in idle mode, meaning that they do not initiate any traffic
to the controller but rather respond to messages sent by the controller.
The goal of the test is to explore the maximum number of idle switches
the controller can sustain, and how a certain-sized topology should be connected
to the controller so that the latter can successfully discover it at the minimum time.

Specifically, the objectives are:
- to find the largest possible number of idle switches connections a controller
  can **accept** and **maintain**
- to find the combination of boot-up-related configuration keys that leads
  to the **fastest successful network boot-up**. We consider a boot-up
  as successful when all network switches have become visible in the
  operational DataStore of the controller.

![](images/sample_results/switch_scalability_idle_mininet_switches/sb_idle_scalability_mininet.png)

During main test execution Mininet switches respond to ECHO and MULTIPART messages
sent by the controller at regular intervals. These types of messages dominate
the total traffic volume during execution. In that sense, the switch scalability
test with idle Mininet switches differs substantially to the corresponding test
with idle MT-Cbench switches, where no traffic at all is being exchanged during
execution.

This test makes use of the [Mininet custom topologies](https://github.com/intracom-telecom-sdn/nstat/wiki/Mininet-custom-topologies)
to boot-up switches in a configurable and controllable manner.

To find the number of switches visible to the controller we query its operational
DataStore using RESTCONF calls from the NorthBound interface.


## Usage

A switch scalability test with Mininet switches can be started by
specifying the following options in NSTAT command line:

- `--test=sb_idle_scalability_mininet`

Under the `stress_test/sample_test_confs/` directory, the JSON files ending in
`_sb_idle_scalability_mininet` can be handled as template configuration files
for this kind of test scenario. You can specify them to the `--json-config` option to run
a sample test. For larger-scale stress tests, have a look at the corresponding
files under the `stress_test/stress_test_confs/` directory.


### Nodes deployment (optional)


### Edit json test configuration file

#### VMs Deployment
*  Follow instructions of [installation wiki](https://github.com/intracom-telecom-sdn/nstat/wiki/Installation)
   up to step 3.
*  Edit file <NSTAT base dir>/vagrant/packaged_multi/Vagrantfile, and remove
   comments from the following section:

   ```bash
   # VMs setup for sample Mininet tests--------------------------------------------
   nstat_node_names = ['ndmn', 'ndcntrlr', 'ndnstat']
   nstat_node_vm_ram_arr = [2048, 16384, 2048]
   nstat_node_vm_cpu_arr = [1, 4, 1]
   ```

   comment out all other sections:

   ```bash
   # VMs setup for sample MT-Cbench tests------------------------------------------
   #nstat_node_names = ['ndnstat', 'ndcntrlr', 'ndcbench']
   #nstat_node_vm_ram_arr = [2048, 16384, 2048]
   #nstat_node_vm_cpu_arr = [1, 4, 1]

<<<<<<< HEAD
*  Edit Vagrant file as follows:
   *   localhost deployment
   *   remote deployment


### Run the test
=======
   # VMs setup for sample Multinet tests-------------------------------------------
   #nstat_node_names = ['mn01', 'mn02', 'mn03', 'ndcntrlr', 'ndnstat']
   #nstat_node_vm_ram_arr = [2048, 2048, 2048, 16384, 2048]
   #nstat_node_vm_cpu_arr = [1, 1, 1, 4, 1]
>>>>>>> branch 'master' of https://github.com/intracom-telecom-sdn/nstat.wiki.git

   # VMs setup for non multinet tests----------------------------------------------
   #nstat_node_names = ['mn01']
   #nstat_node_vm_ram_arr = [4096] # in MB
   #nstat_node_vm_cpu_arr = [2] # number of CPUs
   # VMs setup for multinet tests--------------------------------------------------
   #nstat_node_names = ['mn01', 'mn02', 'mn03', 'mn04', 'mn05', 'mn06', 'mn07', 'mn08', 'mn09', 'mn10', 'mn11', 'mn12', 'mn13', 'mn14', 'mn15', 'mn16']
   #nstat_node_vm_ram_arr = [4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096]
   #nstat_node_vm_cp
   ```
*  cd into path <NSTAT base dir>/vagrant/packaged_multi

   ```bash
   cd <NSTAT base dir>/vagrant/packaged_multi
   ```

<<<<<<< HEAD
### Inspect results

Once test execution is over, inspect the results under

```bash

```
=======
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
   ssh vagrant@192.168.100.22
   ```

   the password to connect is vagrant.
*  Edit json file /home/vagrant/nstat/stress_test/sample_test_confs/lithium_sr3/lithium_sb_idle_scalability_mininet.json
   and change the following lines changing IP addresses and SSH credentials:

   ```json
   "nstat_node_spec":"/nstat/vagrant/node_nstat/Vagrantfile",
   "nstat_host_ip":"127.0.0.1",
   "nstat_node_ip":"192.168.100.22",
   "nstat_node_ssh_port":"22",
   "nstat_node_username":"vagrant",
   "nstat_node_password":"vagrant",

   "controller_node_spec":"/nstat/vagrant/node_controller/Vagrantfile",
   "controller_host_ip":"127.0.0.1",
   "controller_node_ip":"192.168.100.21",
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

#### Run the test

In order to run the test

*  cd into /home/vagrant/nstat

   ```bash
   cd /home/vagrant/nstat
   ```
*  Execute the following command

   ```bash
   export CONFIG_FILENAME="lithium_sb_idle_scalability_mininet"
   export WORKSPACE='/home/vagrant/nstat'
   export PYTHONPATH=$WORKSPACE
   export OUTPUT_FILENAME=$CONFIG_FILENAME
   export RESULTS_DIR=results_"$CONFIG_FILENAME

   python3.4 ./stress_test/nstat_orchestrator.py \
       --test="sb_idle_scalability_mininet" \
       --ctrl-base-dir=$WORKSPACE/controllers/odl_lithium_sr3_pb/ \
       --sb-generator-base-dir=$WORKSPACE/emulators/multinet/ \
       --json-config=$WORKSPACE/stress_test/sample_test_confs/lithium_sr3/$CONFIG_FILENAME".json" \
       --json-output=$WORKSPACE/$OUTPUT_FILENAME"_results.json" \
       --html-report=$WORKSPACE/report.html \
       --output-dir=$WORKSPACE/$RESULTS_DIR/
   ```
*  Inspect results under the path /home/vagrant/nstat/results_lithium_sb_idle_scalability_mininet
>>>>>>> branch 'master' of https://github.com/intracom-telecom-sdn/nstat.wiki.git


## Configuration keys

The configuration keys that must be specified in the JSON configuration file are:

| config key                              | type                     | description                                       |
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
| `nb_generator_node_spec`                | string                   | Vagrant provisioning script for NorthBound flow generator VM |
| `nb_generator_run_handler`              | string                   | executable for starting NorthBound flow generator (relative to `--nb-generator-base-dir` command line parameter) |
| `nb_generator_host_ip`                  | string                   | IP Address of the Host machine where the NorthBound flow generator VM will be created |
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
| `controller_cpu_shares`                 | number                   | the percentage of CPU resources of the physical machine to be assigned to the controller process [CPU Shares](https://github.com/intracom-telecom-sdn/nstat/wiki/Capping-controller-and-generator-CPU-resources-in-collocated-tests) |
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
| `java_opts`                             | array of strings         | java options parameters (we use this usually to define java VM memory and garbage collector configuration) |
| `plots`                                 | array of plot objects    | configurations for plots to be produced after the test |

The array-valued configuration keys shown in bold are the test dimensions of the
test scenario. The stress test will be repeated over all possible combinations
of their values.

The most important configuration keys are
- `mininet_size`: defines the total number of switches in the network
  (controls switch scalability).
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
| `controller_cpu_shares`                | number            | the percentage of CPU resources of the physical machine, allocated to the controller process |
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
