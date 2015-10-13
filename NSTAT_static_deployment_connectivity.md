# NSTAT static deployment and connectivity

## Description

The general work flow of NSTAT is depicted in the figure below.

![](images/NSTAT_static_deployment_connectivity.png)

This figure depicts the distributed model of NSTAT, fully implemented as we plan 
to develop it in future releases. The first step towards this implementation is to
create the appropriate Vagrant provisioning file that creates interconnected VMs 
on separate Hosts. In our scenario we want to create 2 VMs on 2 different hosts. 
The second step is to perform manually a stress test, running 
OpenDaylight controller on one VM and Cbench on the other. The same will also 
be done using Mininet on one VM and OpenDaylight controller on the other.

### The big picture. Description of targeted NSTAT functionality

As we see from the above figure we separate 2 subnets. 
-  **VMs subnet**:  through this all VMs communicate with each other. 
-  **hosts subnet**: through which the hosts, which are phisical machines, 
   communicate with each other. 
The host on which NSTAT is running will have 2 IP addresses on its ethernet 
interface, one on each subnet.

Initially, NSTAT will use the IP address that belongs to the hosts subnet to 
make provisioning actions for the VMs. These provisioning actions (transfere 
of files and execution of provisioning scripts), are made with the use of ssh 
protocol. The VMs, their number and network configuration, will be described 
inside the test configuration file given as input to the NSTAT.

After the provisioning of VMs, NSTAT will use the VMs subnet to setup the 
testing environment in them (setup/start OpenDaylight controller on controller 
VM and setup/start Cbench or Mininet instances on the rest VMs). For the 
testing environment setup actions, again ssh protocol will be used.

Having initialized the testing environment, NSTAT will start the testing 
procedure. During this procedure, again the VMs subnet will be used. In this 
step the communication between NSTAT and VMs will performed with the use of REST 
API calls. 

Finally, after the completion of testing procedure, NSTAT will collect results 
and generate the report of test.

### Static deployment and connectivity implementation

As we mentioned earlier the first step towards the final multihost/multiVM 
implementation, is to create a Vagrant provisioning file, that creates 
interconnected VMs on different hosts. These VMs must have an interface that is 
bridged to the host's physical network interface. Also as a provisioning step we 
must configure an IP address on VMs interface, inside the VMs subnet. The lines 
in Vagrant provisioning file that do these actions are the following.

'''bash
     # Create a bridged interface with the host's physical interface
     nstat_machine.vm.network :public_network, bridge: nstat_vm_bridge_interface_name

     # Assign IP address to the VM bridged interface, that belongs to the VMs subnet
     config.vm.provision :shell, privileged: true, inline: 'sudo ifconfig eth2 192.168.64.15 netmask 255.255.255.0 up'
'''

Because we use an already added box in Vagrant environment, in order to execute 
the above mentioned provisioning action of assigning IP address, we have to run 
the `vagrant up` command using the `--provision` option.

```bash
vagrant up --provision
```

We use the vagrant file inside the `nstat/vagrant/packaged` folder. Running this 
vagrant file, on separate hosts, changing only the IP address in the above 
mentioned line, we can have 2 interconnected VMs.

We can then install opendaylight controller in one of these VMs and run Cbench 
or Mininet on the other to perform manually a stress test.
