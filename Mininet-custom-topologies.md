# Mininet custom topologies

## Motivation

Mininet custom topologies is a topology generator for booting
customized network topologies with Openflow network switches. This topology generator
exploits the [Mininet Low-level API](https://github.com/mininet/mininet/wiki/Introduction-to-Mininet#apilevels)
which utilizes OpenFlow enabled software switches and Linux OS networking
features. With this tool we can initialize and start topologies of switches in
 a flexible and customizable way, concerning the
* type of topology we want to initialize. Currently the supported topology
  types are:
    1. Disconnected topologies (low connectivity complexity - no links
       between switches)
    2. Linear topologies (medium connectivity complexity - one link per switch)
    3. Mesh topologies (high connectivity complexity - each switch has a link
       with all rest switches of the topology)
* size of topology (number of switches and number of connected hosts per switch)
* gradually start of topology by defining
    1. **group size**: number of switches that start simultaneously
    2. **group delay**: the amount of time in milliseconds that we wait between
       each group start
Additionally we have the advantage of utilizing the latest versions of
OpenFlow protocol and with minor modifications we can adapt different types
OpenFlow enabled software switches (In the current implementation we use
OpenVSwitch).

Mininet custom topologies functionality follows the same handling logic with
MT-Cbench. Mininet topology handlers are located under
```$NSTAT_SRC/emulators/mininet``` and their use is explained at
[Mininet handlers](https://github.com/mininet/mininet/wiki/Mininet-custom-topologies#mininet-handlers) section.

Given the aforementioned features, custom topologies functionality in Mininet
provides NSTAT

    *  to create networks with better approach to reality, since Openflow
    network switches support latest implementations of Openflow (significant
    advantage compared with MT-Cbench since it supports switches up to
    Openflow 1.0)
    *  to create custom user defined topologies
    *  to use different types of software switches (other than OpenVSwitch:
    OpenFlow enabled software switch) as Mininet API is a frontend decoupled of
    \switch implementations.

## Features

The core component of topology generator is a REST server, through which we
can send REST requests and manage the lifecycle of and the above mentioned
attributes of a topology. The implementation of the server is inside the
following file.
```$NSTAT_SRC/emulators/mininet/mininet_custom_boot.py```.

If we suppose that the IP address of the host machine of the topology
generator is 192.168.64.17, then in order to start the REST server we must
provide the following command.
```bash
sudo python mininet_custom_boot.py --rest-host 192.168.64.17 --rest-port 3333
```

At that point we can send REST requests to the REST server from any
interconnected machine in the same subnet with the host machine of the
rest server, using for example `curl` Linux command line tool. Yet for that
reason special `handlers` have been developed, for more details see the
following sections,
[Mininet handlers](https://github.com/mininet/mininet/wiki/Mininet-custom-topologies#mininet-handlers)
section.

The current implementation of creating Mininet custom network topologies
supports at the moment the execution of *idle tests* (in contrast with
MT-Cbench) since topology switches do not send any traffic to the controller
such as packet in events for flow modifications. In this case, topology switches
respond on every request they receive by the controller, such as LLDP requests
or requests for statistics.

Below a short example of creating a Linear topology of 10 switches is
presented

## Usage

1. start OpenDaylight controller using one of the available handlers i.e
   ```bash
   $NSTAT_SRC/controllers/odl_lithium_sr3_pb/start_no_dlux.sh
   ```
2. start Mininet server
   ```bash
   sudo python mininet_custom_boot.py --rest-host 192.168.64.17 --rest-port 3333
   ```
3. initialize Mininet topology
   ```bash
   python init_topology_handler.py '192.168.64.17' '3333' '192.168.64.16' '6653' 'LinearTopo' '3' '1' '10' '2'
   ```
4. start Mininet topology
   ```bash
   python start_topology_handler.py '192.168.64.17' '3333'
   ```
5. get switches for Mininet topology
   ```bash
   python get_switches_handler.py '192.168.64.17' '3333'
   ```
6. stop Mininet topology
   ```bash
   python stop_topology_handler.py '192.168.64.17' '3333'
   ```

## Mininet handlers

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
