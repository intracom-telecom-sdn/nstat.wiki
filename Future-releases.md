# Future Releases

Future NSTAT features, within the coming releases are presented below. NSTAT
users are encouraged to send comments/proposals or new ideas at
[nstat-support@intracom-telecom.com](mailto:nstat-support@intracom-telecom.com).

- **Automated node management and orchestration**: apart from executing the test
  on multiple nodes as mentioned at
  [mutlinode test execution section](https://github.com/intracom-telecom-sdn/nstat/wiki/Code-design#multinode-test-execution), NSTAT
  could additionally take over the lifecycle management and orchestration of the
  nodes themselves, based on some appropriate technology (e.g. virtual machines,
  containers, etc.).

- **Multi-node MT-Cbench implementation**: to emulate SDN networks at even larger
  scale, we intend to extend MT-Cbench to be able to run in a distributed
  fashion on multiple nodes. To avoid retrofitting, we are thinking of
  re-implementing part or the whole of (MT-)Cbench logic using some more
  suitable programming model. The [actor model](http://en.wikipedia.org/wiki/Actor_model)
  seems to be a natural fit for this purpose, due to its event-driven
  and state-machine semantics, and its [out-of-the-box scale-up and
  scale-out](http://akka.io/) capabilities.

-  **Multinet integration in NSTAT**: Multinet is a direct expansion of
 [Mininet custom topologies](https://github.com/intracom-telecom-sdn/nstat/wiki/Mininet-custom-topologies)
 mininet topology generator. For more details visit [Multinet wiki page](https://github.com/intracom-telecom-sdn/multinet).

-  **Profiling support for controller**: We are planning to integrate the
automated usage of profiling tools for Java, such as
[Java Mission Control JMC](http://www.oracle.com/technetwork/java/javaseproducts/mission-control/java-mission-control-1998576.html)
 or [flamegraphs](http://www.brendangregg.com/flamegraphs.html), in order to get
 a profiling report, integrated with the existing report.

-  **Automated max values exploration**: Currently we try to explore the best
operational parameters, by exhaustively exploring the cartesian product of all
dimensions of the experiment. We are planning to integrate an optimization
algorithm, for controller's performance max values exploration. In this way we
will prune the investigation space of test dimensions. We will investigate which
algorithm (i.e `Hill climbing` algorithm e.t.c.) fits better to the optimization
problem we want to solve.