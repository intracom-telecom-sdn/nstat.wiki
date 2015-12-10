# Capping controller and generator CPU resources in collocated tests

## Rationale

In MT-Cbench and Northbound generator based tests, where the controller must co-exist with the MT-Cbench
or Northbound generator on the same machine, NSTAT provides the ability to bind the controller
and generator processes and their threads in user-specified, non-overlapping
CPU subsets. The target is to emulate isolated environments, avoiding
interference between the controller and generator. This feature will become
obsolete in future releases of NSTAT, where all involved components will run on
a dedicated node.

## Configuring CPU shares

Configuration of CPU shares for controller and generator respectively is made
through the

- `controller_cpu_shares`
- `cbench_cpu_shares`
- `nb_generator_cpu_shares`

configuration keys within the input JSON file. These keys are optional and must be configured
when we run both controller and generators on localhost. This is the case when we have
the following values to the keys

- `"cbench_host_ip":"127.0.0.1"`
- `"cbench_node_ip":"127.0.0.1"`
- `"controller_host_ip":"127.0.0.1"`
- `"controller_node_ip":"127.0.0.1"`
- `"nb_generator_host_ip":"127.0.0.1"`
- `"nb_generator_node_ip":"127.0.0.1"`


The CPU shares keys accept a number which represents the percentage of total system CPUs
that should be allocated for controller and generator respectively. The
allocated CPUs are non-overlapping so that controller/generator co-allocation is
avoided.

For example, in a 32-core system the following configuration:

- `"controller_cpu_shares":75`
- `"cbench_cpu_shares":25`

allocates 24 CPUs to the controller and 8 CPUs to the generator. The percentages
should sum up to 100, otherwise an exception is thrown by NSTAT.

**Special case**: in the case when a percentage of 100 or 0 is provided for a
controller/generator process. NSTAT will not enforce any CPU affinity for that
process, practically letting the OS to schedule the process threads anywhere on
the system.

## Performance results

The following active scalability test results demonstrate the effect of
isolating controller and generator into their own CPU space respectively.

The experiments were run with the following setup:
- 32-core server, 256GB RAM
- OpenDaylight Helium SR3 ("RPC drop-test" mode)
- MT-Cbench generator ("Latency" mode)
- 100 switches per thread
- varying number of threads
- 2 internal generator repeats, 20 seconds each
- 2 repeats per experiment

With no isolation at all (100/100 shares), successful executions for only up to
1000 switches (10 generator threads) were adopted. After that, MT-Cbench was
failing with `msgbuf_read()=0` or `-1` errors, *probably* due to forced
disconnections by the controller.


Throughput when both the generator and the controller use the whole system

![](images/throughput_cpu_shares_100_100.png)

On the other hand, enforcing CPU isolation enabled successful test completion
for up to 4000 switches (larger thread counts were not tried). As expected,
gradually increasing the controller share to CPUs from 25/75, to 50/50 and
finally 75/25, allowed the controller to run with consistently  better
performance, as shown respectively in the following figures.

![25/75 shares throughput](images/throughput_cpu_shares_25_75.png)

![50/50 shares throughput](images/throughput_cpu_shares_50_50.png)

![75/25 shares throughput](images/throughput_cpu_shares_75_25.png)
