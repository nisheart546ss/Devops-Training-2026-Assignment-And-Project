# NimbusCart Infrastructure & Architecture Report

## Framework & Architecture Choices
* **API Framework:** Flask (Python) was chosen for its lightweight footprint and clean integration with PostgreSQL via `psycopg2`.
* **Database Engine:** PostgreSQL hosted within an isolated data VPC via Amazon RDS.

---

## Task A Answers (Manual Pre-Verification)
1. **Missing Return Route in `data-vpc`:** Omitting the return route back to `app-vpc`'s CIDR inside the data-vpc route table causes outbound database queries from the app tier to reach the database, but return response packets fail to cross back over the peering link, breaking connections via asymmetric routing.
2. **No NAT Gateway on DB Subnet:** The database subnet doesn't require a NAT Gateway because it only handles incoming traffic requests from the private app-tier subnet and does not initiate outward requests to the general internet.

---

## Task C Conceptual Answers
1. **Multi-AZ Subnet Group for RDS:** RDS demands a subnet group spanning multiple availability zones even for single-AZ instances to safely accommodate backend failover maintenance or scaling logic.
2. **VPC Peering vs. Transit Gateway:** VPC Peering offers direct, low-latency links ideal for 2-VPC communication. Transitioning to a Transit Gateway is recommended when scaling hub-and-spoke topologies beyond 3 interconnected VPCs.
3. **App Tier Image Pull via NAT:** The private app instance manages external communication or package retrievals by routing traffic dynamically through the public subnet's shared NAT Gateway.
4. **Stateful Security Groups vs. Stateless NACLs:** Security groups automatically trace and allow return traffic streams, whereas stateless NACLs require manual configuration of explicit return rules over ephemeral ports.
5. **Local-Exec Disadvantages:** `local-exec` operations execute commands directly on the local runner rather than managing remote infrastructure states, making them untrackable by Terraform. It is accepted here purely for quick image setup stages.
6. **Backend.tf Bootstrapping Problem:** `backend.tf` cannot configure a remote S3 backend using resources inside that same deployment context because Terraform must establish its state storage before executing configuration maps.
