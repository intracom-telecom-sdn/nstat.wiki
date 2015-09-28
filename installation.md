<style>
.markdown-body img {
    max-width: 800px;
    box-sizing: border-box;
    width: 100%;
    height: auto;
}
</style>

# NSTAT installation

NSTAT installation requires certain build tools/dependencies to be present on
the machine where stress tests are about to run. Preparation steps for the
NSTAT running environment are given below:

1. Prepare an isolated environment for running NSTAT, (standalone VM)
2. Clone NSTAT within the VM
3. Run NSTAT within the VM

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
$ git clone https://github.com/intracom-telecom-sdn/nstat.git $NSTAT_SRC
cd $NSTAT_SRC/vagrant/base
```

### Step 3 - Create base box VM with necessary dependencies

For creating a vagrant base box machine with all NSTAT necessary dependencies.

```
cd $NSTAT_SRC/vagrant/base
```
and edit the ```Vagrant``` file based on your hosts hardware specifications.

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
NSTAT_SRC='nstat'
$ git clone https://github.com/intracom-telecom-sdn/nstat.git $NSTAT_SRC
```
and then run a test as described in

### Step 5 - Inspect results

```bash
$ firefox $NSTAT_SHARED/report.html
```

For other test cases, set accordingly the `--test` and `--json-config`
options to the values mentioned in [active](https://github.com/intracom-telecom-sdn/nstat/wiki/SB-Active-Test) and [idle test](https://github.com/intracom-telecom-sdn/nstat/wiki/SB-Idle-Test) pages.



