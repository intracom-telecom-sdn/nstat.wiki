# Capping controller and generator CPU resources

## Rationale

In order to emulate isolated environments for the controller and generator, 
NSTAT provides the capability to bind the controller and generator in 
user-specified, non-overlapping CPU subsets. This way we can avoid interference
between controller and generator threads which might lead to suboptimal behaviours, 
as we show below. 

## Configuring CPU shares

To configure CPU shares for the controller and generator, the `controller_cpu_shares`
and `generator_cpu_shares` [configuration keys](https://github.com/intracom-telecom-sdn/nstat/wiki/NSTAT#configuration-keys) are used. These keys accept a
number which represents the percentage of total system CPUs that should be allocated
for the controller and generator. The allocated CPUs are non-overlapping to avoid 
controller/generator co-location.

For example, in a 32-core system the following configuration: 
- `"controller_cpu_shares":75`
- `"generator_cpu_shares":25`

allocates 24 CPUs to the controller and 8 to the generator. 

The percentages should sum to 100, otherwise an exception is thrown. 

A special case is when a percentage of 100 or 0 is provided for a process. In that 
case, NSTAT will not enforce any CPU affinity for that process, practically letting
the OS to schedule the process threads anywhere on the system. 

## Performance results

The following active scalability test results demonstrate the effect of isolating 
controller and generator into their own CPU space. 

The experiments were run with the following setup:
- 32-core server, 256GB RAM
- OpenDaylight Helium SR3 ("RPC drop-test" mode)
- MT-Cbench generator ("Latency" mode)
- 100 switches per thread
- varying number of threads
- 2 internal generator repeats, 20 seconds each 
- 2 repeats per experiment 

With no isolation at all (100/100 shares), we managed to get successful executions
for only up to 1000 switches (10 generator threads). After that, MT-Cbench was failing 
with `msgbuf_read()=0` or `-1` errors, probably due to forced disconnections by the 
controller. 

![Throughput when both the generator and the controller use the whole system](images/throughput_cpu_shares_100_100.png)

On the other hand, enforcing CPU isolation enabled successful test completion
for up to 4000 switches (we did not try larger thread counts). As expected,
gradually increasing the controller share to CPUs from 25/75, to 50/50 and
finally 75/25, allowed the controller to run with consistently  better
performance, as shown respectively in the following figures. 

![25/75 shares throughput](images/throughput_cpu_shares_25_75.png)

![50/50 shares throughput](images/throughput_cpu_shares_50_50.png)

![75/25 shares throughput](images/throughput_cpu_shares_75_25.png)

