# Future Releases

Some of the features we are thinking of providing in future releases 
are given below. We encourage to send any comments, proposals or new ideas at
[nstat-support@intracom-telecom.com](mailto:nstat-support@intracom-telecom.com).

- **Multi-node test execution**: currently, all test entities (controller, 
  generator, NSTAT) run on the same machine. With multi-node execution the 
  user will be able to schedule the controller and generator to run on 
  different machines. 

- **Integration of [OpenDaylight NorthBound performance tests](https://wiki.opendaylight.org/view/CrossProject:Integration_Group:Performance_Tests#RESTCONF_Performance_.26_Scale_Tools_2)**: these tests are developed within the OpenDaylight community and 
  are used to benchmark the DataStore performance of controller. 
  We will explore how we could integrate them in NSTAT to take additionally
  advantage of the automated experimental space exploration provided by the tool.  

- **Automated node management and orchestration**: apart from executing the test
  on multiple nodes as mentioned above, NSTAT could additionally take over 
  the lifecycle management and orchestration of the nodes themselves, based on 
  some appropriate technology (e.g. virtual machines, containers, etc.). 

- **Multi-node MT-Cbench implementation**: to emulate SDN networks at even larger 
  scale, we intend to extend MT-Cbench to be able to run in a distributed 
  fashion on multiple nodes. To avoid retrofitting, we are thinking of 
  re-implementing part or the whole of (MT-)Cbench logic using some more
  suitable programming model. The [actor model](http://en.wikipedia.org/wiki/Actor_model)
  seems to be a natural fit for this purpose, due to its event-driven 
  and state-machine semantics, and its [out-of-the-box scale-up and 
  scale-out](http://akka.io/) capabilities. 