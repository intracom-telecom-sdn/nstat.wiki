# Mininet custom topologies

## Description

This is a topology generator that has as a target to utilize Mininet Low-level API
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
REST interface to allow interaction with external users or applications. In the next section we are going to see in more detail this  This
Mininet topology generator gives the option to initialize different topology types. As a
networking element of these topologies we use OpenVSwitch (OpenFlow enabled software switch),
yet other types of software switches might also be used, as Mininet API supports a variety
of software switches.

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
    2. Port number of the Mininet REST server
  * `init_topology_handler.py`: initializes all topology objects (switches and
  hosts connected to switches) but without starting them, so they are not
  connected to the controller. This handler gets the following command line arguments:
    1. IP address of the Mininet REST server
    2. Port number of the Mininet REST server
    3. IP address of the controller
    4. Southbound port number of the controller
    5. Mininet topology type (DisconnectedTopo, LinearTopo or MeshTopo). The
    value of this argument will define the corresponded topology class that is
    going to be instantiated.
    1. Mininet topology size (number of topology switches)
    2. Mininet group size
    3. Mininet group delay (in milliseconds)
    4. Mininet hosts per switch
  * `start_topology_handler.py`: it starts all the network elements of the
  topology so they become visible from the controller. The topology network
  elements are not started all in once, but in group sizes defined as parameter
  in the `init_topology_handler.py` and with delay between each group, which is
  also defined in `init_topology_handler.py`. This handler gets the following
  command line arguments:
    1. IP address of the Mininet REST server
    2. Port number of the Mininet REST server
  * `stop_topology_handler.py`: it stops and destroys all topology elements
  (switches and hosts). This handler gets the following command line arguments:
    1. IP address of the Mininet REST server
    2. Port number of the Mininet REST server
