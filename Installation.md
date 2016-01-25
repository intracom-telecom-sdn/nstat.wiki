# NSTAT Installation

NSTAT requires a number of third-party software packages to be installed on the
target execution environment to be able to run its tests.

The following sections provide instructions on how to install NSTAT dependencies
and run the toolkit in dedicated VM-based environments using
[Vagrant](https://www.vagrantup.com/). Vagrant offers an easy way to create,
configure and reproduce portable VM-based execution environments.

In brief, the steps are:

1. Install VirtualBox/Libvirt and Vagrant
2. Clone NSTAT code in the host machine
3. Create a Vagrant base image with the necessary dependencies
4. Create a VM instance from the base image
5. Clone NSTAT code in the VM and run a stress test
6. Inspect results

If you want to run NSTAT natively on your host machine, the provisioning scripts
located under `/vagrant/base/provisioning` provide guidelines regarding the
third-party software you need to install to satisfy NSTAT's dependencies.

### Step 1 - VirtualBox/Libvirt Vagrant installation

To install VirtualBox, refer to [VirtualBox.org](https://www.virtualbox.org/)
(ver. 5.0 or higher).

To install [libvirt](http://libvirt.org/), refer to [libvirt installation manual](https://help.ubuntu.com/lts/serverguide/libvirt.html)

To install Vagrant, refer to [Vagrant documentation](https://docs.vagrantup.com/v2/installation/index.html)
(ver. 1.7.1 or higher).

#### Essential vagrant plugins

-    vagrant-mutate (1.0.4) or higher
-    vagrant-proxyconf (1.5.2) or higher
-    vagrant-scp (0.5.7) or higher
-    vagrant-share (1.1.5, system) or higher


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

If you sit behind a proxy, set the `RUNNING_ENV` variable in `Vagrantfile`
as follows:

```rb
RUNNING_ENV = 'with-proxy'
```

and specify the address of your own proxy server:

```rb
http_proxy = 'http://x.x.x.x:xxxx'
```

If no proxy is used, `RUNNING_ENV` should be set as follows:

```rb
RUNNING_ENV = 'no-proxy'
```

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
for using the 'libvirt' provider. To do this

```bash
vagrant mutate trusty64 libvirt
```
If you face [QEMU Version Compatibility](https://github.com/sciurus/vagrant-mutate/wiki/QEMU-Version-Compatibility)
issues then run the steps below. The idea is to patch the *.vmdk file (that
corresponds to 'ubuntu/trusty64' box) to VMDK2 format and then patch it back
to VMDK3. To do this find all your local *.vmdk files

```bash
sudo find . -print |  grep -i '.*[.]vmdk'
```


```bash
wget https://raw.githubusercontent.com/erik-smit/one-liners/master/qemu-img.vmdk3.hack.sh
bash ./qemu-img.vmdk3.hack.sh <file path to the vmdk file you want to patch>
> /home/$username/.vagrant.d/boxes/trusty64/0/virtualbox/box-disk1.vmdk is VMDK3.
> Patching to VMDK2.
```
Once patching to VMDK2 is over, perform the mutation action to the corresponding
box, i.e

```bash
vagrant mutate trusty64 libvirt
```
Run this script again when you're done to patch it back to VMDK3.

```bash
./qemu-img.vmdk3.hack.sh <file path to the vmdk file you want to patch>
```

Once this step is over, take a

```bash
vagrant box list
```
where you should see something like

```bash
nstat_vm_base   (libvirt, 0)
nstat_vm_base   (virtualbox, 0)
```
which says that there are two boxes of ```nstat_vm_base```, one with virtualbox
support and one with ```libvirt```.

### Step 4 - Create a VM instance from the base box

To create a new VM instance from `nstat_vm_base` image, edit
`$NSTAT_SRC/vagrant/packaged/Vagrantfile` as follows:

```rb
nstat_vm_basebox = 'nstat_vm_base'
ENV['VAGRANT_DEFAULT_PROVIDER'] = 'virtualbox'
#ENV['VAGRANT_DEFAULT_PROVIDER'] = 'libvirt'
```

comment out for the proper vagratn default provider and run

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

NSTAT separates its components functionality so that it can run on different nodes, that
can either be physical machines or Virtual Machines, VMs. In this section we
will describe how to run NSTAT distributed in different VMs that run on the
same physical machine, using the Vagrant provisioning scripts to create the desired VMs.

Depending on the test we want to run and the components we need,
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

If we run the test
```bash
$NSTAT_SRC/stress_test/sample_test_confs/lithium_DS_sb_active_scalability_mtcbench.json
```
The nodes we are going to need are
*  **node_nstat**
*  **node_controller**
*  **node_cbench**

### Nodes networking configuration and test running

All node VMs must be interconnected and inside the same subnet. We assuming
subnet 192.168.64.xx, is used for this purpose.

First we must clone the NSTAT code inside the physical machine where the VMs
are going to be created.
```bash
export NSTAT_SRC=$HOME/nstat
git clone https://github.com/intracom-telecom-sdn/nstat.git $NSTAT_SRC
cd $NSTAT_SRC/vagrant/node_nstat/
```
edit Vagrantfile located under ```$NSTAT_SRC/vagrant/node_nstat/```

by replacing provisioning action

```bash
config.vm.provision :shell, privileged: true, inline: 'sudo ifconfig eth1 192.168.64.xxx netmask 255.255.255.0 up'
```
with ip: i.e 192.168.64.15.

Note that Vagrantfile will also bridge VM eth1 adapter of every VM node
with  *eth_xx* adapter of physical machine. The *eth_xx*
 adapter name depends on the setup of the physical machine and is the adapter
 through which the physical machine has access to the internet or private
 network. Therefore, variable ```nstat_vm_bridge_interface_name```, has also
 to be set accordingly, i.e

```rb
nstat_vm_bridge_interface_name='eth_xx'
```
The above steps were made for **node_nstat**, the VM where NSTAT orchestrator
will run. Relevant actions must be made for **node_controller** and
**node_cbench** by properly editing the respective Vagrantfiles under

*   ```$NSTAT_SRC/vagrant/node_controller/```
*   ```$NSTAT_SRC/vagrant/node_cbench/```

If we assume that we use the following ip addresses for the VMs in 192.168.64.xx
subnet

*  **node_nstat**: 192.168.64.15
*  **node_controller**: 192.168.64.16
*  **node_cbench**: 192.168.64.18

then the same ip addresses must be put as values to all `*_node_ip`
configuration keys in
```bash
$NSTAT_SRC/stress_test/sample_test_confs/lithium_DS_sb_active_scalability_mtcbench.json
```

After we have finished all the configuration we can start all the VMs by
running the command
```bash
vagrant up --provision
```
inside the directory path of the `Vagrantfile` of each VM we want to start.
We must have followed steps from 1 to 3 we described in `NSTAT installation
section` first, in order to create the `base box`, which is used
for the creation of all the rest Vagrant VMs.

We are now ready to run the test by ssh into **node_nstat**. To do this we run
the command
```bash
vagrant global-status
```
and we get an output similar to the following
```bash
id       name             provider     state      directory
------------------------------------------------------------------------------------------
xxxxxxx  vm_nstat         virtualbox   running    /<home_dir>/nstat/vagrant/node_nstat
xxxxxxx  vm_cbench        virtualbox   running    /<home_dir>/nstat/vagrant/node_cbench
xxxxxxx  vm_controller    virtualbox   running    /<home_dir>/nstat/vagrant/node_controller
```
We then use the `id` of the VM we want to connect with ssh, the `vm_nstat`,
running the following command
```bash
vagrant ssh xxxxxxx
```
and after we connect we run inside it the following command.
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
in order to run the test we want.

In this example we see how we can run a multinode NSTAT execution using VMs
as nodes for NSTAT components. We could use physical nodes instead and an
example showing how to do this is presented
[here](https://github.com/intracom-telecom-sdn/nstat/wiki/NSTAT#multinode-test-execution-on-physical-nodes).

### Node resources

When creating a new VM instance from `nstat_vm_base` image, compute resources can
be edited within the Vagrantfile through variables

```rb
nstat_vm_ram = 'xxxxx'
nstat_vm_cpus = 'xx'
```
Since for example node_controller requires demanding resources, recommended
default values are

```rb
nstat_vm_ram = '16384'
nstat_vm_cpus = '6'
```
Resources for the rest of the nodes can be set accordingly. Recommended values
are
* node_cbench
```rb
nstat_vm_ram = '2048'
nstat_vm_cpus = '1'
```
* node_mininet (depends on the number of mininet switches that will be up)
```rb
nstat_vm_ram = '1024'
nstat_vm_cpus = '1'
```
* node_nstat
```rb
nstat_vm_ram = '512'
nstat_vm_cpus = '1'
```
* node_nb_generator
```rb
nstat_vm_ram = '521'
nstat_vm_cpus = '1'
```
* node_controller
```rb
nstat_vm_ram = '16384'
nstat_vm_cpus = '6'
```

### Prepare Vagrant box for libvirt

```bash
You have qemu 1.6.2 installed. This version cannot read some virtualbox boxes.
If conversion fails, see below for recommendations.
https://github.com/sciurus/vagrant-mutate/wiki/QEMU-Version-Compatibility
```

