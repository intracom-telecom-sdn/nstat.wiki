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

### Step 4 - Create a VM instance from the base box

To create a new VM instance from `nstat_vm_base` image, edit
`$NSTAT_SRC/vagrant/packaged/Vagrantfile` as follows:

```rb
nstat_vm_basebox = 'nstat_vm_base'
ENV['VAGRANT_DEFAULT_PROVIDER'] = 'libvirt'
```

if you want virtualbox provider, which is the default vagrant provider, then
comment out the above line.

To create the VMs, run the following command.

```bash
cd $NSTAT_SRC/vagrant/packaged/
vagrant up --provision
```

Then query the global status for all your Vagrant environments

```bash
vagrant global-status
```

which should return

```bash
id       name                  provider     state    directory
--------------------------------------------------------------------------------
xxxxxxx  nstat_vm_base         virtualbox   poweroff   nstat/vagrant/base
xxxxxxx  nstat_vm_packaged     virtualbox   running    nstat/vagrant/base
```

Now, you can connect to the `nstat_vm_packaged` VM instance by running

```bash
vagrant ssh nstat_vm_packaged
```

### Step 5 - Clone NSTAT code in VM and run a sample stress test

Once logged in into the VM clone the NSTAT code as follows:

```bash
export NSTAT_SRC=$HOME/nstat/
git clone https://github.com/intracom-telecom-sdn/nstat.git $NSTAT_SRC
```

we must edit the configuration file of the test we want to run, in this case
this file is
```bash
$NSTAT_SRC/stress_test/sample_test_confs/lithium_DS_sb_active_scalability_mtcbench.json
```
and change the values of configuration keys that are responsible for the
ssh connection establishment described in
[NSTAT usage](https://github.com/intracom-telecom-sdn/nstat/wiki/NSTAT#configuration-keys-relevant-to-multinode-execution)
page (all `*_node_ip` configuration keys must have "127.0.0.1" value).

Then run an active switch scalability test with MT-Cbench
as described in [NSTAT usage](https://github.com/intracom-telecom-sdn/nstat/wiki/NSTAT#usage)
page, using the following command.

```bash
export PYTHONPATH=$NSTAT_SRC
export MAVEN_OPTS="-Xmx1048m -XX:MaxPermSize=512m"

python3.4 $NSTAT_SRC/stress_test/nstat_orchestrator.py \
          --test="sb_active_scalability_mtcbench" \
          --ctrl-base-dir=$NSTAT_SRC \
          --sb-generator-base-dir=$NSTAT_SRC \
          --json-config=$NSTAT_SRC/stress_test/sample_test_confs/lithium_DS_sb_active_scalability_mtcbench.json \
          --json-output=results.json \
          --html-report=report.html \
          --output-dir=results/
```

### Step 6 - Inspect results

Once the test is over, open the HTML report generated into the output directory:

```bash
firefox results/report.html
```
## Multi-node test execution (Running NSTAT on Virtual Machines)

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

which can be deployed depending on the test we want to run. For example, the
test
```bash
$NSTAT_SRC/stress_test/sample_test_confs/lithium_DS_sb_active_scalability_mtcbench.json
```
can run within

*  **node_nstat**
*  **node_controller**
*  **node_cbench**

independent nodes, where NSTAT itself, SDN controller and MT-Cbench generator
 can run respectively.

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

```rb
nstat_node_names = ['ndcntrlr', 'ndmininet', 'ndnstat', 'ndcbench']
nstat_node_vm_ram_arr = [16384, 2048 , 2048 , 2048]
nstat_node_vm_cpu_arr = [2, 2, 2, 2]
```
are responsible for defining the nodes' names and the ram plus cpu resources
that will be reserved for each node (Virtual Machine). There, the user can
specify all necessary nodes for an NSTAT test.  For deploying

*  **node_nstat**: 2CPUs, 2Gb RAM
*  **node_controller** : 32CPUs, 32Gb RAM
*  **node_cbench**: 8CPUs, 8Gb RAM

the aforementioned parameters are defined as follows

```rb
nstat_node_names = ['ndnstat', 'ndcntrlr', 'ndcbench']
nstat_node_vm_ram_arr = [2048, 32768 , 8192]
nstat_node_vm_cpu_arr = [2, 32, 8]
```
After finish editing the Vagrantfile and running

```bash
vagrant up
```
all three nodes will be deployed under the private network

```rb
nstat_nodes_private_network_ip = '192.168.10.xx'
```

The Vagrantfile script assigns consecutive IP addresses for each node starting
from the first node of the array ```nstat_node_names```.

```rb
nstat_nodes_private_network_ip = '192.168.10.xx'
```
Therefore once ```vagrant up``` is over, all three nodes will have the
characteristics shown below

*  **node_nstat**: 2CPUs, 2Gb RAM, '192.168.10.xx'
*  **node_controller** : 32CPUs, 32Gb RAM, '192.168.10.xx' + 1
*  **node_cbench**: 8CPUs, 8Gb RAM, '192.168.10.xx' + 2

Taking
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
ssh vagrant@192.168.10.xx
```

Once connected to the VM i.e 'nstat_ubuntu_box_'$username'_'$ip'_ndnstat
```$NSTAT_SRC``` is by default cloned under

```bash
/home/vagrant/$NSTAT_SRC
```

Make sure that you ping all other nodes with IPs '192.168.10.xx' + 1,
'192.168.10.xx' + 2, plus the physical host with IP '192.168.10.xx'. In order
to run the test we want we simply need to clone NSTAT withi the ```ndnstat```
node

```bash
export PYTHONPATH=$NSTAT_SRC
export MAVEN_OPTS="-Xmx1048m -XX:MaxPermSize=512m"

python3.4 $NSTAT_SRC/stress_test/nstat_orchestrator.py \
          --test="sb_active_scalability_mtcbench" \
          --ctrl-base-dir=$NSTAT_SRC \
          --sb-generator-base-dir=$NSTAT_SRC \
          --json-config=$NSTAT_SRC/stress_test/sample_test_confs/lithium_DS_sb_active_scalability_mtcbench.json \
          --json-output=results.json \
          --html-report=report.html \
          --output-dir=results/
```


We could use physical nodes instead and an example showing how to do this is
presented
[here](https://github.com/intracom-telecom-sdn/nstat/wiki/NSTAT#multinode-test-execution-on-physical-nodes).

### Prepare Vagrant box for libvirt

```bash
You have qemu 1.6.2 installed. This version cannot read some virtualbox boxes.
If conversion fails, see below for recommendations.
https://github.com/sciurus/vagrant-mutate/wiki/QEMU-Version-Compatibility
```

