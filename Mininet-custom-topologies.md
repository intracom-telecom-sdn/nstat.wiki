# Mininet custom topologies

## Description

This is a sub-project that has as a target to utilize Mininet Low-level API
([Understanding the Mininet API](https://github.com/mininet/mininet/wiki/Introduction-to-Mininet#apilevels))
and provide a framework for customized boot of topologies. Mininet API provides 
a front end for creating virtual network topologies, with the use of OpenFlow 
enabled software switches and Linux OS networking features. In this way we can 
have networks with better approach to reality, as they support newer versions 
of OpenFlow protocol and have implementations of more of its features. This gives a 
significant advantage compared to Cbench or MT-Cbench, as these generators do not 
support newer versions of OpenFlow protocol, they implement a very limited subset of its 
features and they do not give the option of creating a variety of different topology types. 
Based on Mininet API we have created out custom topology generation tool, which provides a 
REST interface to allow interaction with external users or applications. This 
Mininet topology generator gives the option to initialize different topology types, 
that are modeled as `classes` Each supported topology provides methods that 
allow **management** and **modification** operations. We see these methods in detail 
in the **Architecture** section.

## Architecture

### Files and class structure

The Mininet custom topologies framework consists of the following files under
the path `emulators/mininet`
  * `CustomBootedTopo.py`: contains a `superclass` named `CustomBootedTopo`
  with all topology common methods and attributes
  * Topology classes: these are classes that extend `CustomBootedTopo`
  superclass and implement specific topologies. Currently we support three main
  topology types
        *  `DisconnectedTopo`: creates a topology where there are no connections
    (`Links`) between the network elements (`OpenVSwitches`). The implementation
    of this class is in file `DisconnectedTopo.py`
        *  `LinearTopo`: creates a topology where each network element is sequentially
    connected to the next one. The implementation of this class is in file
    `LinearTopo.py`
        * `MeshTopo`: creates a topology where each network element has a
    connection with all the other in the topology. The implementation of this
    class is inside the `MeshTopo.py`

### Public methods

As mentioned above the methods are separated into 2 main categories:
* **management methods**
  * `init_topology()`: Initialization of a new topology with specified attributes.
  In this state the network elements are inactive and disconnected from the
  controller.
  * `start_topology()`: Start of the topology. In this state the network elements
  become activated and connected to the controller. The way this activation is
  done, is defined through the attributes we set during the `initialization` phase.
  * `stop_topology()`: Stop of the topology. The network elements become inactive
  and destroyed, including their hosts.
  * `ping_all()`: Each host pings all the other hosts of the topology.
  * `get_switches()`: Returns the total number of network elements of the topology
  (`OpenVSwitches`).
* **modification methods**
  * `add_switches()`: Addition of network elements with specified number of hosts
  connected on them. The addition is performed in such a way so that the final
  topology is the same type with the original.
  * `remove_switches()`: Deletion of network elements, including the connected
  hosts on them. The deletion is performed in such a way so that the final
  topology is the same type with the original.

### Attributes

Through the attributes, that can be modified through the constructor of the
classes, we can specify the topology characteristics and operations of the
methods.
  * `controller_ip`: controller's IP address. Used to connect the topology
  switches to the controller
  * `controller_port`: controller's southbound port number. Used to connect the
  topology switches to the controller
  * `switches`: the total number of switches of the topology
  * `group_size`: the number of switches in each addition group.
  Switches are started in groups and not all in once. This attribute affects
  both `start_topology()` and `add_switches()` methods.
  * `group_delay_ms`: the delay between each group addition (in (ms)). This
  attribute affects both `start_topology()` and `add_switches()` methods.
  * `hosts_per_switch`: number of hosts per switch.

# Mininet REST server

## Description

In order to support the functionality of all Mininet tests, we have implemented
a REST server that is designed to run on a separate node. It uses the
**Mininet custom topologies** framework's methods, to perform operations such
as starting a topology, with `OpenVSwitch` as network element and connect it on
an active controller. These methods are exposed and can be called through REST
requests. Note that only some of the public framework's methods can be used
through REST calls. In our test implementation these requests can be done with
the use of `handlers` that we analyze in next section. The implementation of
the REST server can be found in folder `emulators/mininet`, file
`mininet_custom_boot.py`.

With the current implementation we can support only `idle` tests. By this we
mean that topology switches respond on every request they receive by the
controller (such as LLDP requests or requests for statistics), but they do not
send any traffic to the controller, such as packet in events for flow modifications.


## Handlers

For every operation on Mininet REST server we use specific handlers that make
calls to the exposed methods. These handlers can be found under the path
`emulators/mininet` and they all have the suffix `_handler`. In the next list
we see these handlers and the arguments they get.
  * `get_switches_handler.py`: return the number of network elements of the
  topology and get the following parameters as command line arguments:
    1. IP address of the Mininet REST server
    1. Port number of the Mininet REST server
  * `init_topology_handler.py`: initializes all topology objects (switches and
  hosts connected to switches) but without starting them, so they are not
  connected to the controller. This handler gets the following command line arguments:
    1. IP address of the Mininet REST server
    1. Port number of the Mininet REST server
    1. IP address of the controller
    1. Southbound port number of the controller
    1. Mininet topology type (DisconnectedTopo, LinearTopo or MeshTopo). The
    value of this argument will define the corresponded topology class that is
    going to be instantiated.
    1. Mininet topology size (number of topology switches)
    1. Mininet group size
    1. Mininet group delay (in milliseconds)
    1. Mininet hosts per switch
  * `start_topology_handler.py`: it starts all the network elements of the
  topology so they become visible from the controller. The topology network
  elements are not started all in once, but in group sizes defined as parameter
  in the `init_topology_handler.py` and with delay between each group, which is
  also defined in `init_topology_handler.py`. This handler gets the following
  command line arguments:
    1. IP address of the Mininet REST server
    1. Port number of the Mininet REST server
  * `stop_topology_handler.py`: it stops and destroys all topology elements
  (switches and hosts). This handler gets the following command line arguments:
    1. IP address of the Mininet REST server
    1. Port number of the Mininet REST server
