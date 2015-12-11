# NSTAT Installation

NSTAT requires a number of third-party software packages to be installed on the
target execution environment to be able to run its tests.

The following sections provide instructions on how to install NSTAT dependencies
and run the toolkit in dedicated VM-based environments using
[Vagrant](https://www.vagrantup.com/). Vagrant offers an easy way to create,
configure and reproduce portable VM-based execution environments.

In brief, the steps are:

1. Install VirtualBox and Vagrant
2. Clone NSTAT code in the host machine
3. Create a Vagrant base image with the necessary dependencies
4. Create a VM instance from the base image
5. Clone NSTAT code in the VM and run a stress test
6. Inspect results

If you want to run NSTAT natively on your host machine, the provisioning scripts
located under `/vagrant/base/provisioning` provide guidelines regarding the
third-party software you need to install to satisfy NSTAT's dependencies.

### Step 1 - VirtualBox and Vagrant installation

To install VirtualBox, refer to [VirtualBox.org](https://www.virtualbox.org/)
(ver. 5.0 or higher).

To install Vagrant, refer to [Vagrant documentation](https://docs.vagrantup.com/v2/installation/index.html)
(ver. 1.7.1 or higher).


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

### Step 4 - Create a VM instance from the base box

To create a new VM instance from `nstat_vm_base` image, edit
`$NSTAT_SRC/vagrant/packaged/Vagrantfile` as follows:

```rb
nstat_vm_basebox = 'nstat_vm_base'
```

and run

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

and then run an active switch scalability test with MT-Cbench
as described in [NSTAT usage](https://github.com/intracom-telecom-sdn/nstat/wiki/NSTAT#usage) page.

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
## Multi-node test execution

Purpose of the  multinode test execution is to have NSTAT components running on
different individual nodes. In the example below, three different nodes will be
utilized where three individual NSTAT components will run. NSTAT components are
1) controller 2) cbench 3) node_mininet (is needed for the mininet related tests)
 4) node_nb_generator (is needed for the [Flow scalability tests](https://github.com/intracom-telecom-sdn/nstat/wiki/Flow-scalability-test-with-idle-Mininet-switches))
 5) nstat tool itself. All three nodes are running under
individual hosts (physical machines).


NSTAT nodes to be prepared are

*  node_nstat (virtual machine running on physical host H1)
*  node_controller (virtual machine running on physical host H2)
*  node_cbench (virtual machine running on physical host H3)
*  node_mininet (virtual machine running on physical host H4)
*  node_nb_generator (virtual machine running on physical host H5)

### Node networking

Physical hosts (host H1 - H5) are assumed to be connected under the
 same subnet. For creating node_nstat under subnet: 192.168.64., with
 ip:192.168.64.xxx within H1,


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
with ip: i.e 192.168.64.18.

Note that Vagrantfile will also bridge VM eth1 adapter of every VM node
with  *eth_xx* adapter of physical hosts H1 - H5 respectively. The *eth_xx*
 adapter that is different for each host H1 - H5, is the adapter through which
 Host machines are interconnected. Therefore, variable
 ```nstat_vm_bridge_interface_name```, has also to be set accordingly, i.e

```rb
nstat_vm_bridge_interface_name='eth_xx'
```

*    node_controller can be deployed either on H1 or on a different host i.e H2
*    node_cbench can be deployed either on H1 or on a different host i.e H3
*    node_mininet can be deployed either on H1 or on a different host i.e H4

by properly editing the respective Vagrantfiles under

*   ```$NSTAT_SRC/vagrant/node_controller/```
*   ```$NSTAT_SRC/vagrant/node_cbench/```
*   ```$NSTAT_SRC/vagrant/node_mininet/```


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