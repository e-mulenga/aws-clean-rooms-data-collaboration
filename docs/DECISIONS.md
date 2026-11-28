# Architecture decisions

## ADR-1: Everything in Ireland through the `ireland` alias
Status: accepted. Clean Rooms is not offered in af-south-1 and reads same-Region Glue tables, so the data path sits in eu-west-1.

## ADR-2: Pseudonymise before upload
Status: accepted. Identifiers are keyed-hashed on the owner's side so that no clear identifier leaves South Africa. The key is not stored in this repository.

## ADR-3: Aggregation analysis rules
Status: accepted. Members can only run aggregate queries that join the tables, group by listed dimensions and return rows backed by at least N distinct identities. List and custom rules were not used: list rules return row-level identifiers and custom rules need analysis templates (roadmap).

## ADR-4: AWS-managed encryption in Ireland
Status: accepted. Landing Zone keys are af-south-1 keys.

## ADR-5: Declared Glue tables, no crawler
Status: accepted. The schema is code reviewed in a pull request and a crawler would add cost and nondeterminism.

## ADR-6: One repository for creator and invited member
Status: accepted. `create_collaboration` switches between creating the room and joining one.

## ADR-7: awscc for analysis rules and associations
Status: accepted. The aws provider has no resources for them; both providers target eu-west-1.

## ADR-8: Athena for validation only
Status: accepted. Collaborators never query each other's data through Athena.

## ADR-9: Query logging on
Status: accepted. It is the audit trail of what each member asked.

## ADR-10: Terraform only
Status: accepted. Commands, scripts and CI use `terraform`.
