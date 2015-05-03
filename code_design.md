# Code Design

NSTAT leverages the conciseness and flexibility of Python to quickly prototype and 
integrate new functionality. We have opted for a design approach where overall
test complexity is not centralized in a single entity but rather distributed
across:
- the **test code** itself 
- the **test configuration** 
- the controllers/generators **handling logic** 

NSTAT modularity and inter-operability with different controllers and generators
is facilitated by decoupling the test logic from the controller/generator handling 
logic. 

The current NSTAT version has strived to keep most test cases as **generic** and 
**independent** from specific implementations as possible, yet there are some 
cases that have been developed with specific controller or generator 
implementations in mind and therefore are bound to them. 

Specifically:
- the generator binding logic has been designed with mostly Cbench/MT-Cbench
  in mind. For example, the API for the generator run handler has been directly 
  adopted by the most important arguments of Cbench and MT-Cbench. Moreover, 
  the generator output format expected by the NSTAT monitoring logic is that printed
  by Cbench. 
- the idle tests have been implemented assuming the OpenDaylight controller, due 
  to the way the controller is being queried for installed switches. 
  
In future releases we plan to raise the above limitations by transferring these
implementation dependencies from test code to controller/generator handling code.

## Controller handlers conventions 

The following conventions are assumed by the test code and should be implemented
by the handling logic of a controller:

1. **Build handler**: 
    - expected behaviour: builds the controller
    - prereqs: should be executable
    - input arguments: none
    - exit status: `0` in case of success, `non-zero` otherwise
1. **Start handler**:
    - expected behaviour: starts the controller so that a switch can connect to it
    - prereqs: should be executable
    - input arguments: none
    - exit status: `0` in case of success, `non-zero` otherwise
1. **Stop handler**:
    - expected behaviour: stops the controller so that no switch can connect to it
    - prereqs: should be executable
    - input arguments: none
    - exit status: `0` in case of success, `non-zero` otherwise
1. **Status handler**:
    - expected behaviour: queries the controller status
    - prereqs: should be executable
    - input arguments: none
    - output: `1` if controller is running, `0` otherwise
    - exit status: not checked
1. **Cleanup handler**:
    - expected behaviour: cleans-up any files produced during build
    - prereqs: should be executable
    - input arguments: none
    - exit status: `0` in case of success, `non-zero` otherwise


## Generator handlers conventions 

The following conventions are assumed by the test code and should be implemented
by the handling logic of a generator:

1. **Build handler**: 
    - expected behaviour: builds the generator
    - prereqs: should be executable
    - input arguments: none
    - exit status: `0` in case of success, non-zero otherwise
1. **Run handler**:
    - expected behaviour: runs the generator based on the specified arguments. 
        - at the beginning, it connects the emulated switches to the controller. 
        - after, it actively sends OF traffic to the controller in iterations. 
        - at the end of each iteration, the generator reports observed controller 
          performance for the finished iteration (in terms of total responses per msec)
    - prereqs: should be executable
    - input arguments: (positional)
        - `$1`: controller IP (string)
        - `$2`: controller port (number)
        - `$3`: number of generator threads (number)
        - `$4`: number of OF switches simulated per generator thread (number)
        - `$5`: number of total simulated OF switches  (number)
        - `$6`: delay in msec between creation of generator threads (number)
        - `$7`: delay in msec before generator threads start transmitting OF 
                traffic (number)
        - `$8`: duration in msec of a generator internal iteration (number)
        - `$9`: total number of internal iterations (number)
        - `$10`: number of hosts (MACs) simulated by the generator (number)
        - `$11`: number of initial internal iterations that should be ignored as
                 "warmup" iterations (number)
        - `$12`: generator mode, one of `"Latency"` or `"Throughput"` (string)
    - output: after each iteration, the generator should report observed 
      performance in a message containing the following string: `total = NNN.N per ms`, 
      where `NNN.N` is a numeric value representing the observed responses per ms.
    - exit status: `0` in case of success, non-zero otherwise
1. **Cleanup handler**:
    - expected behaviour: cleans-up any files produced during build
    - prereqs: should be executable
    - input arguments: none
    - exit status: `0` in case of success, non-zero otherwise

## Code structure

| Path                                             | Description                                     |
|--------------------------------------------------|-------------------------------------------------|
| `controllers/`                                   | handlers for various controller implementations |
| `controllers/odl_helium_sr3_pb/`                 | handlers for OpenDaylight Helium SR3 (prebuilt version) |
| `docker/`                                        | Dockerfiles for builds and test cases |
| `emulators/`                                     | handlers/implementation for various generator implementations |
| `emulators/mt_cbench/`                           | handlers and implementation for MT-Cbench |
| `emulators/cbench/`                              | handlers and implementation for Cbench |
| `stress_test/`                                   | test implementations and test configurations |
| `stress_test/southbound`                         | SB idle/active tests implementations  |
| `stress_test/sample_test_confs/sb_active/`       | sample test configurations for active SB tests |
| `stress_test/sample_test_confs/sb_idle/`         | sample test configurations for idle SB tests |
| `stress_test/stress_test_confs/sb_active/`       | large-scale test configurations for active SB tests |
| `stress_test/stress_test_confs/sb_idle/`         | large-scale test configurations for idle SB tests |
| `util/`                                          | generic Python utility functions |

### OpenDaylight Helium SR3 handlers 

The folder `controllers/odl_helium_sr3_pb` contains the following handlers for 
OpenDaylight Helium SR3. 
- `build.sh`: downloads (if not already existing under `/opt`) and extracts in 
  the same directory (`odl_helium_sr3_pb`) the zip file of prebuilt distribution
- `start_droptestRPC.sh`: starts OpenDaylight controller with `drop-test` 
  feature in "RPC mode"
- `start_droptestDS.sh`: starts OpenDaylight controller with `drop-test` feature 
  in "DataStore mode"
- `stop.sh`: stops the controller
- `status.sh`: queries the controller status 
- `clean.sh`: removes files extracted from `build.sh` 
  
   
