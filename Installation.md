# NSTAT Installation

NSTAT requires a number of third-party software packages to be installed on the
target execution environment to be able to run its tests.

The following sections provide instructions on how to install and run NSTAT in
dedicated VM-based environments using [Vagrant](https://www.vagrantup.com/).
Vagrant offers an easy to configure, reproducible and portable way to create
VM-based execution environments.


### Step 1 - VirtualBox and Vagrant installation

To install VirtualBox, refer to [VirtualBox.org](https://www.virtualbox.org/)
(ver. 5.0 or higher).

To install Vagrant, refer to [Vagrant documentation](https://docs.vagrantup.com/v2/installation/index.html)
(ver. 1.7.1 or higher).

If you sit behind a proxy, install in addition the `vagrant-proxyconf` plugin
as follows:

```bash
vagrant plugin install vagrant-proxyconf
```

### Step 2 - Clone NSTAT code

Clone the NSTAT code in the current directory by running:

```bash
export NSTAT_SRC=$(pwd)"/nstat"
git clone https://github.com/intracom-telecom-sdn/nstat.git $NSTAT_SRC
```

### Step 3 - Create a Vagrant base image ("base box") with the necessary dependencies

```bash
cd $NSTAT_SRC/vagrant/base
```

Edit the `Vagrantfile` to specify the default amount of memory and CPUs for the
corresponding VM:

```
nstat_vm_ram = '2048'
nstat_vm_cpus = '2'
```

If you sit behind a proxy, then set the `RUNNING_ENV` variable in `Vagrantfile`
as follows:

```rb
RUNNING_ENV = 'with-proxy'
```

and also specify the address of your own proxy server:

```rb
http_proxy = 'http://x.x.x.x:xxxx'
```

with the proxy server address.

If no proxy is used, `RUNNING_ENV` should be set as follows:

```rb
RUNNING_ENV = 'no-proxy'
```

To build the base image, simply run:

```bash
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

To create a new VM instance from `nstat_vm_base` image, edit
`$NSTAT_SRC/vagrant/packaged/Vagrantfile` as follows:

```rb
nstat_vm_basebox = 'nstat_vm_base'
```

and run

```bash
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

### Step 4 - Clone NSTAT code

Once logged in to the VM clone the NSTAT code as follows:

```bash
export NSTAT_SRC=$(pwd)'/nstat'
git clone https://github.com/intracom-telecom-sdn/nstat.git $NSTAT_SRC
```

and then run an active switch scalability test with MT-Cbench
as described in [NSTAT usage](https://github.com/intracom-telecom-sdn/nstat/wiki/NSTAT#usage) page.

```bash
# --------------------------------------------------------------
# lithium_DS_sb_active_scalability_mtcbench
# --------------------------------------------------------------
pwd
CONFIG_FILENAME="lithium_DS_sb_active_scalability_mtcbench"

PARENT_DIRECTORY=$(dirname $WORKSPACE)
export PYTHONPATH=$WORKSPACE
export MAVEN_OPTS="-Xmx1048m -XX:MaxPermSize=512m"
export no_proxy='localhost,127.0.0.1'

export RESULTS_DIR=$WORKSPACE"_Results"
export OUTPUT_FILENAME=$CONFIG_FILENAME

# test execution
# --------------------------------------------------------------
python3.4 ./stress_test/nstat_orchestrator.py \
          --test="sb_active_scalability_mtcbench" \
          --ctrl-base-dir=$WORKSPACE/ \
          --sb-generator-base-dir=$WORKSPACE/ \
          --json-config=$WORKSPACE/stress_test/stress_test_confs/$CONFIG_FILENAME".json" \
          --json-output=$WORKSPACE/$OUTPUT_FILENAME"_results.json" \
          --html-report=$WORKSPACE/report.html \
          --output-dir=$WORKSPACE/$RESULTS_DIR/

```


### Step 5 - Inspect results

Once the test is over, go into the output directory specified above and
inspect the results:

```bash
cd $WORKSPACE/$RESULTS_DIR/
firefox /report.html
```
