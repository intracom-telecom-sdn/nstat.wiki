# NSTAT Installation

NSTAT requires a number of third-party software packages to be installed on the
target execution environment to be able to run its tests.

The following sections provide instructions on how to install NSTAT dependencies
and run the toolkit in dedicated VM-based environments using
[Vagrant](https://www.vagrantup.com/). Vagrant offers an easy to configure,
reproducible and portable way to create VM-based execution environments.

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
vagrant up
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
## Remote deployment

For running NSTAT components on multiple nodes, repeat steps 4 to 5. In the
example below we assume three different nodes. All three nodes are running under
individual hosts (physical machines).

NSTAT nodes

*  node_nstat (virtual machine running on physical host 1)
*  node_controller (virtual machine running on physical host 2)
*  node_cbench (virtual machine running on physical host 3)

### Node networking

Physical hosts are assumed to be connected under the same subnet. For creating
a node_nstat under subnet: 192.168.64.xxx


### Controller node
To create a new VM instance from `nstat_vm_base` image, edit
`$NSTAT_SRC/vagrant/node_controller/Vagrantfile` as follows:

```rb
nstat_vm_ram = '8192'
nstat_vm_cpus = '4'
```