# NSTAT installation

NSTAT installation requires a certain environment (build tools/packages) to be
present on the machine where tests are about to run. Preparation steps for the
NSTAT running environment are given below:

1. prepare an isolated environment for running NSTAT, (standalone VM),
2. clone NSTAT within the VM,
3. run NSTAT within the VM.

For preparing the isolated standalone VM, the [Vagrant](https://www.vagrantup.com/)
project is adopted.

## Vagrant-based installation and execution

### Step 1

#### Install VirtualBox

Refer to [VirtualBox.org](https://www.virtualbox.org/) (ver. 5.0 or higher)

#### Install vagrant

Refer to [Vagrant documentation](https://docs.docker.com/installation/)
for instructions on how to install Vagrant (ver. 1.7.1 or higher) on your
system. Install also the `vagrant-proxyconf plugin`. For doing this run

```bash
vagrant plugin install vagrant-proxyconf
```

### Step 2 - Clone NSTAT code

Clone the NSTAT code by running

```bash
export NSTAT_SRC=$(pwd)'/nstat'
NSTAT_SRC='nstat'
$ git clone https://github.com/intracom-telecom-sdn/nstat.git $NSTAT_SRC
```

### Step 3 - Create a vagrant base box VM with necessary dependencies

For creating a vagrant base box machine with all NSTAT necessary dependencies,

```
cd $NSTAT_SRC/vagrant/base
```
and edit the ```Vagrant``` file based on your hosts hardware specifications, i.e

```
nstat_vm_ram= '2048'
nstat_vm_cpus = '2'
```

If you are running under a proxy environment then set within the
```Vagrantfile``` file

```rb
RUNNING_ENV = 'with-proxy'
```
and replace
```rb
http_proxy = 'http://x.x.x.x:xxxx'```
```
with the proxy server address.

Otherwise set

```rb
RUNNING_ENV = 'no-proxy'
```

To start creating the box simply run:

```bash
vagrant up
```
Once the VM setup is over take the vagrant global status
```bash
vagrant global-status
```
and verify that `nstat_vm_base` is listed under the vagrant environments list.
`halt` the running virtual machine by running
```bash
vagrant halt nstat_vm_base
```
Package the virtual machine in a box

```bash
vagrant package --output my_nstat_base.box
```
This command will save the ```my_nstat_base.box``` locally under
`$NSTAT_SRC/vagrant/base`. You can store this file wherever locally which now is
the new image with all the NSTAT dependencies. For adding the
```my_nstat_base.box``` to your vagrant install run

```bash
vagrant box add nstat_vm_base my_nstat_base.box
```
The ```nstat_vm_base``` is a clone ```my_nstat_base.box```  and should now be
available in your home vagrant list. For checking the vagrant list run

```bash
vagrant box list
```
and the ```nstat_vm_base``` should now appear in the list.

For running the ```nstat_vm_base```

```
cd $NSTAT_SRC/vagrant/packaged
```
and replace

```rb
nstat_vm_basebox = 'nstat_vm_base'
```
save and close. For deploying ```nstat_vm_packaged```, run

```bash
vagrant up
```
Take the global status for all your vagrant environments

```bash
vagrant global-status
```
which should present
```bash
id       name                  provider     state    directory
----------------------------------------------------------------------------------

xxxxxxx  nstat_vm_base         virtualbox   poweroff   nstat/vagrant/base
xxxxxxx  nstat_vm_packaged     virtualbox   running    nstat/vagrant/base
```

Connect to the `nstat_vm_packaged` machine

```bash
vagrant ssh nstat_vm_packaged
```

### Step 4 - Clone NSTAT code

Once logged in to the virtual machine ```/home/vagrant/``` clone the nstat code

```bash
export NSTAT_SRC=$(pwd)'/nstat'
NSTAT_SRC='nstat'
$ git clone https://github.com/intracom-telecom-sdn/nstat.git $NSTAT_SRC
```
and then run a test as described in [NSTAT usage](https://github.com/intracom-telecom-sdn/nstat/wiki/NSTAT#usage) page.

### Step 5 - Inspect results

Once the test is over, inspect the results

```bash
$ firefox /report.html
```
at the output directory as described in the [NSTAT usage](https://github.com/intracom-telecom-sdn/nstat/wiki/NSTAT#usage) page.
