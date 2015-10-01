# NSTAT installation

NSTAT installation requires a certain evnironment (build tools/packages) to be
present on the machine where tests are about to run. Preparation steps for the
NSTAT running environment are given below:

1. prepare an isolated environment for running NSTAT, (standalone VM),
2. clone NSTAT within the VM,
3. run NSTAT within the VM.

For preparing the isolated standalone VM, the [Vagrant](https://www.vagrantup.com/)
project is adopted.

## Vagrant-based installation and execution

### Step 1 - Install vagrant

Refer to [Vagrant documentation](https://docs.docker.com/installation/)
for instructions on how to install Vagrant on your system.


* `vagrant-proxyconf plugin` is to be installed if vagrant is running under a
proxy-server. For installing `vagrant-proxyconf plugin` run

```bash
vagrant plugin install vagrant-proxyconf
```

### Step 2 - Clone NSTAT code

Clone the NSTAT code by running

```bash
export NSTAT_SRC=$(pwd)'/nstat'
git clone https://github.com/intracom-telecom-sdn/nstat.git $NSTAT_SRC
cd $NSTAT_SRC/vagrant/base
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

If you are running under a proxy environment then edit ```Vagrantfile``` file
by replacing the ```http_proxy = 'http://x.x.x.x:xxxx'``` server address.
Otherwise leave parameter ```http_proxy``` commented. To start creating the box
simply run:

```bash
vagrant up
```

After the completion of this process you can make sure that everything is ok by running

```bash
vagrant global-status
```

You should see a line in the output similar to the next one

```bash
id       name                            provider     state    directory 
----------------------------------------------------------------------------------

49d497b  nstat_base_box                 virtualbox   running   nstat/vagrant/base
```

you must see the `nstat_base_box` in `running` state.

Once the VM setup is over, package your box by running

```bash
vagrant package --output my_nstat_base.box
```

which will save the ```my_nstat_base.box``` locally under
`$NSTAT_SRC/vagrant/base`. You can store this file wherever locally which now is
the new image with all the NSTAT dependencies. For adding the
```my_nstat_base.box``` to your vagrant install run

```bash
vagrant box add nstat_base_box my_nstat_base.box
```
The ```nstat_base_box``` should now be available in your home vagrant list. For
checking the vagrant list run

```bash
vagrant box list
```
For running the ```nstat_base_box```

```
cd $NSTAT_SRC/vagrant/packaged
```
and replace ```nstat_vm_basebox``` variable

```rb
nstat_vm_basebox = 'nstat_base_box'
```

Also change the variables:
- `nstat_vm_ram` : Defines the RAM of the VM 
- `nstat_vm_cpus`: Defines the number of assigned CPUs for the VM
- `nstat_vm_private_network_ip_vm` : Defines the IP address of the 
  private network (interconnects the host machine with the VM)
- `http_proxy` : As already mentioned in this document

If you want Gui environment to open when machine starts you can remove 
the comment from the line ```vb.gui = true```.

save and close. For deploying ```nstat_vm_basebox```, run

```bash
vagrant up
```
Take the global status for all your vagrant environments

```bash
vagrant global-status
```
Copy the hex id number from the list (i.e ```18d8378```) that corresponds to
your running environment and connect to it by running

```bash
vagrant ssh 18d8378
```

### Step 4 - Clone NSTAT code

Once you are logged in to the virtual machine ```/home/vagrant/``` you can
clone the nstat code

```bash
export NSTAT_SRC=$(pwd)'/nstat'
git clone https://github.com/intracom-telecom-sdn/nstat.git $NSTAT_SRC
```
and then run a test as described in [NSTAT usage](https://github.com/intracom-telecom-sdn/nstat/wiki/NSTAT#usage) page.

### Step 5 - Inspect results

Once the test is over, inspect the results

```bash
firefox /report.html
```
at the output directory as described in the [NSTAT usage](https://github.com/intracom-telecom-sdn/nstat/wiki/NSTAT#usage) page.

### step 6 - Stopping a VM

You can stop a running VM by using the following command

```bash
vagrant halt <id_of_machine>
```
as already mentioned you can get this id with command 

```bash
vagrant global-status
```

Alternatively use shell commands from inside the command-line 
environment of your running machine.

