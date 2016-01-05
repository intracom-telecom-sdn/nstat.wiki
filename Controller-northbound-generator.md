# Controller northbound generator

## Motivation

Given the NSTAT handling logic regarding "traffic" generation (controller's
southbound stress test) to the controller's southbound interface through
MT-Cbench, the idea again is to have separate handlers so that northbound
"traffic" can be generated independently (northbound stress tests).

## Features

- **Multithreaded execution**: For the implementation of this generator we
  have followed the model of **Master and Workers** threads. We have a
  Flow-master thread that does the scheduling of flow operations to the
  Flow-worker threads and synchronizes them, so traffic of RESTCALLS will
  be sent simultaneously to the Northbound interface of the controller.
  After the traffic generation procedure is finished by the Flow-worker
  threads, they join inside the Flow-master thread and they return their
  results in it (failed RESTCONF calls). Then the Flow-master thread polls
  the controllers operational datastore to discover all the successfully
  installed flows and measures the time it takes the controller to make the
  installation procedures. This time is measured from the begining of RESTCALL
  traffic transmission from the worker threads until the point that we
  discover all the expected flows in the operational datastore of the
  controller.

- **Delay before each RESTCONF call**: in this way we control how fast the
  requests are sent to the Northbound interface of the controller.

- **Handler to start the generator and collect the returned results**: following
  the principal of decoupled architecture of NSTAT, for the integration of
  the Northbound generator in NSTAT, we have developed and use a handler
  (<NSTAT_src>/emulators/nb_generator/run_handler.py).

## Usage

For generating independently traffic to the controller's northbound interface
the following steps have to be followed:


1.  start OpenDaylight controller using one of the available handlers i.e
```bash
$NSTAT_SRC/controllers/odl_lithium_sr3_pb/start_no_dlux.sh
```
2.  start Mininet server
```bash
sudo python mininet_custom_boot.py --rest-host 192.168.64.17 --rest-port 3333
```

3.  initialize Mininet topology
```bash
python init_topology_handler.py '192.168.64.17' '3333' '192.168.64.16' '6653' 'LinearTopo' '3' '1' '10' '2'
```

4.  start Mininet topology
```bash
python start_topology_handler.py '192.168.64.17' '3333'
```

5.  get switches for Mininet topology
```bash
python get_switches_handler.py '192.168.64.17' '3333'
```

6.  run northbound generator

```bash
nb_gen.py [-h] --controller-ip CTRL_IP --controller-port CTRL_PORT
                 --number-of-flows NFLOWS --number-of-workers NWORKERS
                 --operation-delay OP_DELAY_MS [--delete-flows]
                 [--discovery-deadline DISCOVERY_DEADLINE_MS]
                 [--restconf-user RESTCONF_USER]
                 [--restconf-password RESTCONF_PASSWORD]
                 [--logging-level LOGGING_LEVEL]

optional arguments:
  -h, --help            show this help message and exit
  --controller-ip CTRL_IP
                        The ip address of the controller.
                        This is a compulsory argument.
                        Example: --controller-ip='127.0.0.1'
  --controller-port CTRL_PORT
                        The port number of RESTCONF port of the controller.
                        This is a compulsory argument.
                        Example: --controller-port='8181'
  --number-of-flows NFLOWS
                        The total number of flow modifications.
                        This is a compulsory argument.
                        Example: --number-of-flows='1000'
  --number-of-workers NWORKERS
                        The total number of worker threads that will be created.
                        This is a compulsory argument.
                        Example: --number-of-workers='10'
  --operation-delay OP_DELAY_MS
                        The delay between each flow operation (in ms).
                        This is a compulsory argument.
                        Example: --operation-delay='5'
  --delete-flows        Flag defining if we are going to have the equivalent delete operations.
                        The default value is False.
                        Example: --delete-flag
  --discovery-deadline DISCOVERY_DEADLINE_MS
                        The deadline to discover flows (in ms).
                        The default value is '240000'.
                        Example: --discovery-deadline='240000'
  --restconf-user RESTCONF_USER
                        The controller's RESTCONF username.
                        The default value is 'admin'.
                        Example: --restconf-user='admin'
  --restconf-password RESTCONF_PASSWORD
                        The controller's RESTCONF password.
                        The default value is 'admin'.
                        Example: --restconf-password='admin'
  --logging-level LOGGING_LEVEL
                        Setting the level of the logging messages.Can have one of the following values:
                        INFO
                        DEBUG (default)
                        ERROR
```
The number of flows can be either added and deleted. This operation is managed
by the ```--delete-flows``` flag. Once the northbound generator is over, the
script either 3 or 5 results

*   time interval between requested flow operations ('add flows' operation)
*   total time for adding flows
*   time interval between requested flow operations ('delete flows' operation)
*   total time for deleting flows
*   number failed flow operations

if ```--delete-flows``` flag is not set then nortbound generator returns the 1)
time interval between requested flow operations, 2) total time spent for adding
flows 3) number of failed flow operations.

7.  stop Mininet topology
```bash
python stop_topology_handler.py '192.168.64.17' '3333'
```


## Flows generation and operations scheduling

The generated flows that are installed to switches are created based on the
following json template:
```json
{
        "flow-node-inventory:flow": [
            {
                "flow-node-inventory:cookie": %d,
                "flow-node-inventory:cookie_mask": 4294967295,
                "flow-node-inventory:flow-name": "%s",
                "flow-node-inventory:hard-timeout": %d,
                "flow-node-inventory:id": "%s",
                "flow-node-inventory:idle-timeout": %d,
                "flow-node-inventory:installHw": true,
                "flow-node-inventory:instructions": {
                    "flow-node-inventory:instruction": [
                        {
                            "flow-node-inventory:apply-actions": {
                                "flow-node-inventory:action": [
                                    {
                                        "flow-node-inventory:drop-action": {},
                                        "flow-node-inventory:order": 0
                                    }
                                ]
                            },
                            "flow-node-inventory:order": 0
                        }
                    ]
                },
                "flow-node-inventory:match": {
                    "flow-node-inventory:ipv4-destination": "%s/32",
                    "flow-node-inventory:ethernet-match": {
                        "flow-node-inventory:ethernet-type": {
                            "flow-node-inventory:type": 2048
                        }
                    }
                },
                "flow-node-inventory:priority": 1,
                "flow-node-inventory:strict": false,
                "flow-node-inventory:table_id": 0
            }
        ]
       }
```
On the above template all elements with % are configurable parameters. For the
above mentioned template as well as the generation installation and deletion
functions of flows, we were based on
[Jan Medved's](https://github.com/opendaylight/integration/tree/master/test/tools/odl-mdsal-clustering-tests/clustering-performance-test)
original scripts.

The total number of flow operations, are distributed among the
`Worker threads`. There is a scheduling function that distributes equally the
total operations to `Workers`, following a round robin algorithm.

Each `Worker` gets a python dictionary, which has elements of keys and flow
operations. The key is the id of the switch, on witch the corresponded flow
operation will be performed. Total flows are distributed equally among
the total switches and can be either addition or deletion operations. This
distribution is also made by the scheduling function that makes the
distribution of flows to `Worker threads` and is made in a way that the
same `Worker thread` will make additions and the equivalent deletion operations
on the same switches.


## Northbound generator handlers

The Northbound generator can be used by NSTAT through a handler. We have only
one handler `run_handler.py` under the path `<NSTAT_src>/emulators/nb_generator/`.
It takes the following command line arguments:
  1. IP address of controller
  2. controller REST interface port (port on which the Northbound
    controller's interface listens for REST requests)
  3. number of nodes (switches) to generate for which controller will generate
    Flow modifications.
  4. total number of requests for Flow modifications that will be performed.
    The supported requests for Flow modifications are addition of new flows
    and deletions of the corresponded flows. These requests are distributed
    to the flow worker threads.
  5. number of flow worker threads to create
  7. delay between thread operations (in milliseconds)
  8. whether to delete or not the added flows (can have the values 'True' or
    'False')
  9. deadline for validation of Flow modifications requests (in milliseconds)
  10. controller NorthBound REST interface username
  11. controller NorthBound REST interface password
  12. Northbound generator logging level (Can be DEBUG, INFO or ERORR. The
    default value is DEBUG)

