# NSTAT Installation

NSTAT requires a number of third-party software packages to be installed on the
target execution environment to be able to run its tests.

The following sections provide instructions on how to install NSTAT dependencies
and run the toolkit in dedicated VM-based environments using
[Vagrant](https://www.vagrantup.com/). Vagrant offers an easy way to create,
configure and reproduce portable VM-based execution environments.

In brief, the steps are:

1. [Install VirtualBox/Libvirt and Vagrant](https://github.com/intracom-telecom-sdn/nstat/wiki/Installation#step-1---virtualboxlibvirt-vagrant-installation)
2. [Clone NSTAT code in the host machine](https://github.com/intracom-telecom-sdn/nstat/wiki/Installation#step-2---clone-nstat-code-in-the-host-machine)
3. [Create a Vagrant base image with the necessary dependencies](https://github.com/intracom-telecom-sdn/nstat/wiki/Installation#step-3---create-a-vagrant-base-image-base-box-with-the-necessary-dependencies)
4. [Create a VM instance from the base image](https://github.com/intracom-telecom-sdn/nstat/wiki/Installation#step-4---create-a-vm-instance-from-the-base-box)
5. [Clone NSTAT code in the VM and run a stress test](https://github.com/intracom-telecom-sdn/nstat/wiki/Installation#step-5---clone-nstat-code-in-vm-and-run-a-sample-stress-test)
6. [Inspect results](https://github.com/intracom-telecom-sdn/nstat/wiki/Installation#step-6---inspect-results)

If you want to run NSTAT natively on your host machine, the provisioning scripts
located under `/vagrant/base/provisioning` provide guidelines regarding the
third-party software you need to install to satisfy NSTAT's dependencies.

### Step 1 - VirtualBox/Libvirt Vagrant installation

To install VirtualBox, refer to [VirtualBox.org](https://www.virtualbox.org/)
(ver. 5.0 or higher).

To install [libvirt](http://libvirt.org/), refer to [libvirt installation manual](https://libvirt.org/compiling.html)

To install Vagrant, refer to [Vagrant documentation](https://docs.vagrantup.com/v2/installation/index.html)
(ver. 1.7.1 or higher).

#### [Essential vagrant plugins](https://www.vagrantup.com/docs/plugins/usage.html)

-    vagrant-mutate (1.0.4) or higher
-    vagrant-proxyconf (1.5.2) or higher
-    vagrant-scp (0.5.7) or higher
-    vagrant-share (1.1.5, system) or higher
-    vagrant-libvirt (0.0.32) or higher


### Step 2 - Clone NSTAT code in the host machine

Clone the NSTAT code in your home directory on the host machine:

```bash
export NSTAT_SRC=$HOME/nstat
git clone https://github.com/intracom-telecom-sdn/nstat.git $NSTAT_SRC
```

### Step 3 - Create a Vagrant base image ("base box") with the necessary dependencies


Edit the `Vagrantfile` located under `$NSTAT_SRC/vagrant/base` to specify the
default amount of memory and CPUs for the corresponding VM:

```
nstat_vm_ram = '2048'
nstat_vm_cpus = '2'
```

If you sit behind a proxy, edit the vagrant base provisioning script

```bash
vim $NSTAT_SRC/vagrant/base/provisioning/provision.sh
```

remove the comments from the following lines

```bash
#export http_proxy='x.x.x.x:xxxx'
#export https_proxy='x.x.x.x:xxxx'
#printf -v no_proxy '%s,' 192.168.100.{1..255};export no_proxy="${no_proxy%,}"",127.0.0.1,localhost";

#echo "http_proxy="$http_proxy | sudo tee -a /etc/environment
#echo "https_proxy="$https_proxy | sudo tee -a /etc/environment
#echo "HTTP_PROXY="$http_proxy | sudo tee -a /etc/environment
#echo "HTTPS_PROXY="$https_proxy | sudo tee -a /etc/environment
#echo "no_proxy="$no_proxy | sudo tee -a /etc/environment
```

and change the values of the lines

```bash
export http_proxy='x.x.x.x:xxxx'
export https_proxy='x.x.x.x:xxxx'
```

to match your proxy configuration settings.

To build the base image, simply run:

```bash
cd $NSTAT_SRC/vagrant/base/
vagrant up
```

If you are running this script for first time, this step will

1.    download a 'virtualbox' base image 'ubuntu/trusty64'
2.    and based on the 'ubuntu/trusty64' image, it will run all provisioning
actions i.e setting of hardware resources, provisioning actions at the end of
the script.

Once the image setup and provisioning is over, consult the Vagrant global status

```bash
vagrant global-status
```

and verify that `nstat_vm_base` is listed under the Vagrant environments list.

The VM that had been started in order to build the image can be now stopped as
follows:

```bash
vagrant halt nstat_vm_base
```

To package the created base box, run:

```bash
vagrant package --output my_nstat_base.box
```

This command will save the `my_nstat_base.box` locally under
`$NSTAT_SRC/vagrant/base`. This box is the image with all NSTAT dependencies.
You can move it around and store it wherever you desire.

To add the newly created box to Vagrant's boxes list, run

```bash
vagrant box add nstat_vm_base my_nstat_base.box
```

`nstat_vm_base` is the name of the created base box as kept in the boxes installed
into Vagrant. To see the installed boxes, run

```bash
vagrant box list
```

and the `nstat_vm_base` should now appear in the list.

By default, Vagrantfile uses the  'virtualbox' provider as mentioned at the
beginning of this step. However, once the 'virtualbox' base image
'ubuntu/trusty64' exists locally on your disk, you can mutate 'ubuntu/trusty64'
for using the 'libvirt' provider. To do this, run

```bash
vagrant mutate trusty64 libvirt
```
If you face [QEMU Version Compatibility](https://github.com/sciurus/vagrant-mutate/wiki/QEMU-Version-Compatibility)
issues you have to patch the *.vmdk file (that
corresponds to 'nstat_vm_base' box) to VMDK2 format and then patch it back
to VMDK3. To do this find, from your root folder ```/``` all your local ```*.vmdk``` files

```bash
sudo find / -print |  grep -i '.*[.]vmdk'
```
and run the commands below for patching the necessary ```*.vmdk``` files.

```bash
wget https://raw.githubusercontent.com/erik-smit/one-liners/master/qemu-img.vmdk3.hack.sh
bash ./qemu-img.vmdk3.hack.sh <file path to the vmdk file you want to patch>
> /home/$username/.vagrant.d/boxes/nstat_vm_base/0/virtualbox/box-disk1.vmdk is VMDK3.
> Patching to VMDK2.
```
Once patching to VMDK2 is over, perform the mutation action to the corresponding
box, i.e

```bash
vagrant mutate nstat_vm_base libvirt
```
Run this script again when you're done, to patch it back to VMDK3.

```bash
./qemu-img.vmdk3.hack.sh <file path to the vmdk file you want to patch>
```

Once this step is over, take a

```bash
vagrant box list
```
which should return

```bash
nstat_vm_base   (libvirt, 0)
nstat_vm_base   (virtualbox, 0)
```
This means that two boxes of ```nstat_vm_base``` are now available. One box with
virtualbox and one with ```libvirt``` provider support respectively.

### Step 4 - Create VM instances from the base box

At that point we can create multiple VM instances with libvirt provider,
having as base the `nstat_vm_base` box. These VMs have all the necessary
components needed from NSTAT to perform stress tests. NSTAT gives the flexibility
to follow many different node schemes. This capability is described in in detail in the next sections.
Nodes can either be virtual or physical machines. This gives a very wide range of
possible schemes, yet we will only present some sample predefined setups as a
paradigm of the test functionality. The VMs and their resources are described as lists inside
the file `$NSTAT_SRC/vagrant/packaged_multi/Vagrantfile` and according to the test we
want to run we modify this file, to create the desired VMs. In order to
present a working example we have created a configuration of VMs. To create
those VMs:

*  edit the file `$NSTAT_SRC/vagrant/packaged_multi/Vagrantfile`

   ```bash
   vim $NSTAT_SRC/vagrant/packaged_multi/Vagrantfile
   ```
*  remove comments from the following lines

   ```rb
   # VMs setup for installation example
   nstat_node_names = ['ndnstat', 'ndcntrlr', 'ndcbench']
   nstat_node_vm_ram_arr = [2048, 16384, 2048]
   nstat_node_vm_cpu_arr = [1, 4, 1]
   ```
*  add comments to the following lines

   ```rb
   # VMs setup for non multinet tests
   #nstat_node_names = ['mn01']
   #nstat_node_vm_ram_arr = [4096] # in MB
   #nstat_node_vm_cpu_arr = [2] # number of CPUs
   # VMs setup for multinet tests--------------------------------------------------
   #nstat_node_names = ['mn01', 'mn02', 'mn03', 'mn04', 'mn05', 'mn06', 'mn07', 'mn08', 'mn09', 'mn10', 'mn11', 'mn12', 'mn13', 'mn14', 'mn15', 'mn16']
   #nstat_node_vm_ram_arr = [4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096, 4096]
   #nstat_node_vm_cpu_arr = [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]
   ```

After preparing the Vagrantfile we will run the following commands:

```bash
cd $NSTAT_SRC/vagrant/packaged_multi/
vagrant up
```

to create the VMs. To make sure that the described VMs have successfully
started run the command:

```bash
vagrant global-status
```

and you should see a list of all VMs and their state (More details are
presented in the following section).

## Multi-node test execution (Running NSTAT distributed on many Virtual or physical Machines)

NSTAT separates its components functionality so that it can run on different
nodes, that can either be physical machines or Virtual Machines, VMs. In this
section we describe how to run NSTAT distributed in different VMs that run on
the same physical machine, using the Vagrant provisioning script to create the
desired VMs.

NSTAT supports the following node types

*  node_nstat (the node where the orchestration of NSTAT will run)
*  node_controller (node where controller is going to run)
*  node_cbench (node where MT-Cbench generator will run)
*  node_mininet (node where
   [custom mininet topology tool](https://github.com/intracom-telecom-sdn/nstat/wiki/Mininet-custom-topologies)
   is going to run)
*  node_nb_generator (node where
   [NorthBound flow generator](https://github.com/intracom-telecom-sdn/nstat/wiki/NorthBound-flow-generator))
   is going to run)
*  multinet_master ([multinet](https://github.com/intracom-telecom-sdn/multinet)
   is a topology generator, capable to create large distributed on multiple
   worker nodes. The multinet_master is the node that orchestrates workers.)
*  multinet_workers (is an element of [multinet](https://github.com/intracom-telecom-sdn/multinet).
   This type of node is controlled by `multinet_master` and is used to
   host a fraction of a large scale network topology)

which can be deployed depending on the requirements of the test we want to run.
For example, the installation example test
```bash
$NSTAT_SRC/stress_test/sample_test_confs/lithium_sr3/lithium_DS_sb_active_scalability_mtcbench_installation_example.json
```
is configured to run on 3 nodes.

*  **node_nstat**: The node where the main NSTAT functionality is going to run.
   This node will have IP address 192.168.100.20.
*  **node_controller**: The node on which the controller will run. This node
   will have IP address 192.168.100.21.
*  **node_cbench**: The node where [MT-Cbench](https://github.com/intracom-telecom-sdn/mtcbench)
   will run. This node will have IP address 192.168.100.22.

### Nodes networking configuration and test running

Clone the NSTAT code within the physical machine where the VMs are going to be
deployed.
```bash
export NSTAT_SRC=$HOME/nstat
git clone https://github.com/intracom-telecom-sdn/nstat.git $NSTAT_SRC
cd $NSTAT_SRC/vagrant/node_nstat/
```
Within the Vagrantfile located under ```$NSTAT_SRC/vagrant/packaged_multi/```
the lines


# VMs setup for installation example

Inside the Vagrant file, all VMs and their resources are defined in the following
lists:

```rb
nstat_node_names = ['ndnstat', 'ndcntrlr', 'ndcbench']
nstat_node_vm_ram_arr = [2048, 16384, 2048]
nstat_node_vm_cpu_arr = [1, 4, 1]
```
these lists are responsible for defining the
*  nodes' names
*  reserved RAM memory
*  reserved CPU resources
for each node (Virtual Machine) and in there, the user, can specify all necessary
nodes for an NSTAT test. The aforementioned parameters are responsible for the
deployment of the following nodes and their resources.

*  **node_nstat**: 1CPUs, 2Gb RAM
*  **node_controller** : 4CPUs, 16Gb RAM
*  **node_cbench**: 1CPUs, 2Gb RAM

Running the command (we did this step in the previous section)

```bash
vagrant up
```
all three nodes will be deployed and interconnected, under the private network

```rb
nstat_nodes_private_network_ip = '192.168.100.xx'
```

The Vagrantfile script assigns consecutive IP addresses for each node starting
from the first node of the array, the `nstat_node`, having the name ```ndnstat```.


The base IP address, which is the IP address of the first deployed VM in the
list of VMs, is defined in the following line of the Vagrantfile.


```rb
nstat_nodes_private_network_ip = '192.168.100.xx'
```

Therefore once ```vagrant up``` is over, all three nodes will have the
characteristics shown below

*  **node_nstat**: 2CPUs, 2Gb RAM, '192.168.100.xx'
*  **node_controller** : 32CPUs, 32Gb RAM, '192.168.100.xx' + 1
*  **node_cbench**: 8CPUs, 8Gb RAM, '192.168.100.xx' + 2

By default in the Vagrantfile we start from IP 192.168.100.20. Also, having
this as the base IP address for provisioning, we have define the IP addresses
of all nodes in the configuration json file for the sample test we use as
reference for this installation guide.

```bash
$NSTAT_SRC/stress_test/sample_test_confs/lithium_sr3/lithium_DS_sb_active_scalability_mtcbench_installation_example.json
```

For more details see the following section of this document and
[configuration keys of NSTAT](https://github.com/intracom-telecom-sdn/nstat/wiki/NSTAT#configuration-keys)

At that point, giving the command:
```bash
vagrant global-status
```
we get an output similar to the following

```bash
id       name                                         provider  state      directory
------------------------------------------------------------------------------------------
xxxxxxx  'nstat_ubuntu_box_'$username'_'$ip'_ndnstat  libvirt   running    /<home_dir>/nstat/vagrant/packaged_multi
xxxxxxx  'nstat_ubuntu_box_'$username'_'$ip'_ndcntrlr libvirt   running    /<home_dir>/nstat/vagrant/packaged_multi
xxxxxxx  'nstat_ubuntu_box_'$username'_'$ip'_ndcbench libvirt   running    /<home_dir>/nstat/vagrant/packaged_multi
```

Make sure that you can ping successfully from the host machine to all nodes and
vice versa. We then use the `id` of the VM we want to connect with ssh

```bash
vagrant ssh xxxxxxx
```

or

```bash
ssh vagrant@192.168.100.xx
```

Once connected to the VM make sure that NSTAT is correctly cloned in the home
directory of vagrant user. This cloning is done during the provisioning
actions of `nstat_vm_base`. The path:

```bash
/home/vagrant/nstat
```

must exist in all VMs.

### Configuration json keys relevant to Multinode execution

NSTAT must be able to initiate SSH connections on nodes that were mentioned on
the previous section. For that reason some configuration keys are necessary
and they are common on all test configuration files.

| Config key                          | type                     | description                                      |
|:------------------------------------|:-------------------------|:--------------------------------------------------|
| `*_node_spec`                       | string                   | Vagrant provisioning script for VM or physical machine (reserved for future releases of NSTAT to support automated provisioning)|
| `*_host_ip`                         | string                   | IP Address of the physical machine where provision script is going to run (reserved for future releases of NSTAT to support automated provisioning)|
| `*_node_ip`                         | string                   | IP Address of the VM (if provisioning creates a VM), or physical machine where NSTAT components are going to run |
| `*_node_ssh_port`                   | string                   | the ssh port of VM or physical machine where NSTAT components are going to run |
| `*_node_username`                   | string                   | username for ssh login in VM or physical machine |
| `*_node_password`                   | string                   | password for ssh login in VM or physical machine |


where * can be one of the following (nstat, controller,
cbench, topology or nb_generator)

### Running the test

Now we are ready to run the NSTAT test. For the needs of this installation
guide we have created an example test configuration file with configuration
options based on the default setup.

*  SSH in the nstat_node
   ```bash
   ssh vagrant@192.168.100.xx
   ```
*  Run the command to execute the sample stress test
   ```bash
   export PYTHONPATH=$NSTAT_SRC
   export NSTAT_SRC=$HOME/nstat

   python3.4 $NSTAT_SRC/stress_test/nstat_orchestrator.py \
             --test="sb_active_scalability_mtcbench" \
             --ctrl-base-dir=$NSTAT_SRC \
             --sb-generator-base-dir=$NSTAT_SRC \
             --json-config=$NSTAT_SRC/stress_test/sample_test_confs/lithium_sr3/lithium_DS_sb_active_scalability_mtcbench_installation_example.json \
             --json-output=results.json \
             --html-report=report.html \
             --output-dir=results/
   ```
*  [Flow scalability test with idle Mininet switches](https://github.com/intracom-telecom-sdn/nstat/wiki/Flow-scalability-test-with-idle-Mininet-switches#deployment)
*  [Flow scalability test with idle Multinet switches](https://github.com/intracom-telecom-sdn/nstat/wiki/Flow-scalability-test-with-idle-Multinet-switches#deployment)
*  [Switch scalability test with active MT-Cbench switches](https://github.com/intracom-telecom-sdn/nstat/wiki/Switch-scalability-test-with-active-MT-Cbench-switches#deployment)
*  [Switch scalability test with idle Mininet switches](https://github.com/intracom-telecom-sdn/nstat/wiki/Switch-scalability-test-with-idle-Mininet-switches#deployment)
*  [Switch scalability test with idle MT-Cbench switches](https://github.com/intracom-telecom-sdn/nstat/wiki/Switch-scalability-test-with-idle-MT-Cbench-switches#deployment)
*  [Switch scalability test with active Multinet switches](https://github.com/intracom-telecom-sdn/nstat/wiki/Switch-scalability-test-with-active-Multinet-switches#deployment)
*  [Switch scalability test with idle Multinet switches](https://github.com/intracom-telecom-sdn/nstat/wiki/Switch-scalability-test-with-idle-Multinet-switches#deployment)
*  [Controller stability test with active MT-Cbench switches](https://github.com/intracom-telecom-sdn/nstat/wiki/Controller-stability-test-with-active-MT-Cbench-switches#deployment)
*  [Switch stability test with idle Multinet switches](https://github.com/intracom-telecom-sdn/nstat/wiki/Switch-stability-test-with-idle-Multinet-switches#deployment)


The above example was created for the needs of presentation of this
installation guide.If you want to run other sample tests too please refere to
the following links for each NSTAT supported test type:

*  [Sample test for Switch scalability test with active MT Cbench switches](https://github.com/intracom-telecom-sdn/nstat/wiki/Switch-scalability-test-with-active-MT-Cbench-switches#deployment)
*  [Sample test for Switch scalability test with active Multinet switches](https://github.com/intracom-telecom-sdn/nstat/wiki/Switch-scalability-test-with-active-Multinet-switches#deployment)
*  [Sample test for Switch scalability test with idle Mininet switches](https://github.com/intracom-telecom-sdn/nstat/wiki/Switch-scalability-test-with-idle-Mininet-switches#deployment)
*  [Sample test for Switch scalability test with idle MT Cbench switches](https://github.com/intracom-telecom-sdn/nstat/wiki/Switch-scalability-test-with-idle-MT-Cbench-switches#deployment)
*  [Sample test for Switch scalability test with idle Multinet switches](https://github.com/intracom-telecom-sdn/nstat/wiki/Switch-scalability-test-with-idle-Multinet-switches#deployment)
*  [Sample test for Flow scalability test with idle Mininet switches](https://github.com/intracom-telecom-sdn/nstat/wiki/Flow-scalability-test-with-idle-Mininet-switches#deployment)
*  [Sample test for Flow scalability test with idle Multinet switches](https://github.com/intracom-telecom-sdn/nstat/wiki/Flow-scalability-test-with-idle-Multinet-switches#deployment)
*  [Sample test for Controller stability test with active MT Cbench switches](https://github.com/intracom-telecom-sdn/nstat/wiki/Controller-stability-test-with-active-MT-Cbench-switches#deployment)
*  [Sample test for Controller stability test with idle multinet switches](https://github.com/intracom-telecom-sdn/nstat/wiki/Switch-stability-test-with-idle-Multinet-switches#deployment)


## Multi-node test execution - on physical nodes

In this installation example we made use of VMs. Yet we could use physical
nodes instead. These physical nodes must have the following charachteristics:

*  They must be interconnected in the same local subnet.
*  Separately to the local area interconnection, they must have an internet
   connection for the provisioning actions.
*  They must have a running SSH service.
*  They must have a user with the capability to execute privileged commands
   passwordless and make ssh connections  (in the provisioning script of the
   `nstat_vm_base`, `$NSTAT_SRC/vagrant/base/provisioning/provision.sh`, a user
   with name jenkins is created with the aforementioned capabilities).
*  Run the provisioning actions of the script `$NSTAT_SRC/vagrant/base/provisioning/provision.sh`
   on each node.

