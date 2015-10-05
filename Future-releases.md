# Future releases

Considered features for future releases are given below. NSTAT users are
encouraged to send any comments, proposals or new ideas at
[nstat-support@intracom-telecom.com](mailto:nstat-support@intracom-telecom.com).

- **Automated node management and orchestration**: apart from executing the test
on multiple nodes as mentioned before, NSTAT can additionally take over the
lifecycle management and orchestration of the nodes themselves, based on some
appropriate technology (e.g. virtual machines, containers, etc.).

- **Multi-node test execution**: currently, all test entities (controller,
generator, NSTAT) run on the same machine. With multi-node execution the user
will be able to schedule the controller and generator to run on different
machines.

- **Distributed Mininet topologies**: this feature will give NSTAT the ability
to launch distributed Mininet topologies with multiple Mininet VMs all connected
to the same controller. This would essentially emulate a large topology
consisting of multiple isolated networks since each Mininet VM will emulate in
this case a topology that is not connected with the rest topologies by any
means.

- **Traffic generation using Mininet**: scope of this feature for NSTAT is to
initiate OpenFlow traffic transmission from Mininet switches so that southbound
active tests with a realistic openflow switch implementation are defined.
Currently no OpenFlow traffic transmission is generated from Mininet switches.

- **Controller profiling capabilities**: NSTAT will be able to automatically
capture traces from the controller execution and utilize profiling tools in
order to provide concise visualizations of its execution profile, that will
further allow to quickly pinpoint hotspots and frequent code-paths.