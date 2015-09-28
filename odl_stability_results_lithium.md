<style>
.markdown-body img {
    max-width: 800px;
    box-sizing: border-box;
    width: 100%;
    height: auto;
}
</style>

# OpenDaylight stability tests results

In this section we present indicative results regarding the stability 
of OpenDaylight **Lithium controller (distribution-karaf-0.3.0-20150608.071156-2372.zip from Nexus)**. 
The objective is to investigate controller performance trends as time passes. 

We used the `stress_test/stress_test_confs/sb_active/stability_mtcbench.json`
configuration file as a baseline, running it for 500 and 16 switches. 

## 500 switches

Configuration:`sb_active/stability_mtcbench_DS_no_restart.json`

- 32-core server, 256GB RAM
- Controller: OpenDaylight Helium SR3 ("DS drop-test" mode)
- MT-Cbench generator ("Latency" mode)
- 50 switches per thread, 10 threads
- 360 **internal repeats**, 10 seconds each (1h total running time)
- 8 seconds delay between thread creation

The plots below show performance and memory usage in time. 

![Performance 500 switches Helium DS Drop test](images/lithium_sb_active_stability_mtcbench_DS_no_restart_throughput.png)
![Memory 500 switches Helium DS Drop test](images/lithium_sb_active_stability_mtcbench_DS_no_restart_memory.png  )

### 16 switches **NOT READY YET**

Configuration:

- 32-core server, 256GB RAM
- Controller: OpenDaylight Lithium ("DS drop-test" mode)
- MT-Cbench generator ("Latency" mode)
- 16 switches per thread, 1 thread
- 360 **internal repeats**, 10 seconds each (1h total running time)

![Performance 16 switches helium DS Drop test](images/ )
![Memory 16 switches helium DS Drop test](images/)

Configuration:`sb_active/stability_mtcbench_RPC_restart.json`

- 32-core server, 256GB RAM
- Controller: OpenDaylight Lithium ("RPC drop-test" mode)
- MT-Cbench generator ("Latency" mode)
- 16 switches per thread, 1 thread
- 360 **external repeats**, 10 seconds each (1h total running time)

![Performance 16 switches helium RPC Drop test](images/lithium_sb_active_stability_mtcbench_restart_RPC_throughput.png )
![Memory 16 switches helium RPC Drop test](images/lithium_sb_active_stability_mtcbench_restart_RPC_memory.png )

Configuration:`sb_active/stability_mtcbench_RPC_no_restart.json`

- 32-core server, 256GB RAM
- Controller: OpenDaylight Lithium ("RPC drop-test" mode)
- MT-Cbench generator ("Latency" mode)
- 16 switches per thread, 1 thread
- 360 **internal repeats**, 10 seconds each (1h total running time)

![Performance 16 switches helium RPC Drop test](images/lithium_sb_active_stability_mtcbench_RPC_no_restart_throughput.png )
![Memory 16 switches helium RPC Drop test](images/lithium_sb_active_stability_mtcbench_RPC_no_restart_memory.png)

## Discussion 

As we mentioned in [active tests](TODO) section, NSTAT makes accurate 
stability measurements exactly because it uses a separate thread to track 
performance online, at internal repeats boundaries, without having to 
restart the network topology. 

We have indeed observed significantly different performance between this 
approach, and the approach of consistently restarting the generator 
externally. The tests were ran with OpenDaylight Lithium at 
"RPC drop-test" configuration. The NSTAT approach showed steady performance
in time, while the external repeats approach showed declining throughput 
(we will provide relevant results in some future update, yet both scenarios
could be easily reproduced with NSTAT). We didn't investigate this issue in 
depth, nevertheless we speculate that external repeats trigger somehow the 
DataStore (e.g. due to remove's/add's of the topology info on the DS, as 
a result of continuous topology dis/re-connections), giving the degrading 
performance we saw above. 
