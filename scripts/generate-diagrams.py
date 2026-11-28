#!/usr/bin/env python3
"""Generate architecture/diagrams/*.png (pip install diagrams; needs graphviz `dot`).

Colour convention:
  blue   = consumed from the AWS Enterprise Landing Zone (read through remote state, never recreated)
  green  = created by this repository in eu-west-1 (Ireland alias)
  amber  = the collaborating organisation (their own account)
  grey   = delivery tooling and people
"""
import os

from diagrams import Cluster, Diagram, Edge
from diagrams.aws.analytics import Athena, Glue, GlueDataCatalog
from diagrams.aws.general import General
from diagrams.aws.integration import SNS, Eventbridge
from diagrams.aws.management import Cloudwatch, Organizations
from diagrams.aws.security import IAM
from diagrams.aws.storage import S3
from diagrams.onprem.client import User, Users
from diagrams.onprem.vcs import Github

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "architecture", "diagrams")
os.makedirs(OUT, exist_ok=True)
LZ = {"bgcolor": "#E8F0FE", "pencolor": "#1A73E8", "style": "rounded", "fontsize": "13"}
IRE = {"bgcolor": "#E6F4EA", "pencolor": "#188038", "style": "rounded", "fontsize": "13"}
PARTNER = {"bgcolor": "#FFF4E0", "pencolor": "#FF9900", "style": "rounded", "fontsize": "13"}
TOOL = {"bgcolor": "#F1F3F4", "pencolor": "#5F6368", "style": "rounded", "fontsize": "13"}
G = {"fontsize": "20", "pad": "0.5", "nodesep": "0.6", "ranksep": "0.9"}


def d(name, title, direction="LR"):
    return Diagram(title, filename=os.path.join(OUT, name), show=False, direction=direction, graph_attr=G, outformat="png")


def room():
    return General("Clean Rooms\ncollaboration")


with d("executive-architecture", "Clean Rooms data collaboration - executive view"):
    with Cluster("Your organisation (this repository)", graph_attr=IRE):
        data = S3("Pseudonymised\ndatasets")
        cr = room()
    with Cluster("Partner organisation", graph_attr=PARTNER):
        pdata = S3("Their pseudonymised\ndatasets")
    out = Users("Approved analysts\n(aggregates only)")
    data >> cr
    pdata >> cr
    cr >> out

with d("landing-zone-integration", "Landing Zone integration: consumed vs created", direction="TB"):
    with Cluster("Landing Zone (consumed - never recreated)", graph_attr=LZ):
        state = S3("Remote state\n(contract v2)")
        keys = Organizations("key_strategy,\neu_west_1 settings")
        oidc = IAM("GitHub OIDC\nprovider")
    with Cluster("This repository (eu-west-1)", graph_attr=IRE):
        stack = General("Terraform stack")
        lake = S3("Data lake")
        cr = room()
    state >> stack
    keys - Edge(style="dotted") - stack
    oidc - Edge(style="dotted") - stack
    stack >> lake
    stack >> cr

with d("data-flow", "Data flow: from raw file to aggregate result"):
    raw = User("Data owner\n(raw data stays\nin their systems)")
    with Cluster("Your pipeline", graph_attr=TOOL):
        pseudo = General("pseudonymise.py\n(keyed hash)")
    with Cluster("eu-west-1", graph_attr=IRE):
        data = S3("Dataset bucket")
        cat = GlueDataCatalog("Glue tables")
        iam = IAM("IAM table-read\n& S3 access")
        ath = Athena("Athena\nvalidation")
        cr = room()
        res = S3("Results bucket")
    raw >> pseudo >> data >> cat >> iam >> cr >> res
    cat >> Edge(style="dashed", label="validate") >> ath

with d("logical-architecture", "Logical architecture", direction="TB"):
    with Cluster("eu-west-1", graph_attr=IRE):
        with Cluster("Storage"):
            data = S3("Dataset bucket")
            res = S3("Results bucket")
        with Cluster("Catalog and access"):
            glue = Glue("Glue database\nand tables")
            role = IAM("table-read and\nresults roles")
        with Cluster("Collaboration"):
            tab = General("Configured tables\n+ aggregation rules")
            assoc = General("Associations")
            room_ = room()
        ath = Athena("Athena workgroup\n(scan limit)")
    data >> glue >> tab >> assoc >> room_ >> res
    role >> assoc
    glue >> ath

with d("network-architecture", "Network view: managed services only, no VPC", direction="TB"):
    with Cluster("Landing Zone (consumed, not used by this stack)", graph_attr=LZ):
        vpc = Organizations("VPCs exist\nbut are not used")
    with Cluster("eu-west-1: public AWS service endpoints over TLS", graph_attr=IRE):
        s3 = S3("S3 (TLS only)")
        cr = room()
        ath = Athena("Athena")
    user = User("Operator /\nCI role")
    user >> s3
    user >> cr
    user >> ath
    vpc - Edge(style="dotted") - cr

with d("security-architecture", "Security architecture", direction="TB"):
    with Cluster("Controls (eu-west-1)", graph_attr=IRE):
        pseudo = General("1. Keyed-hash identifiers\nbefore upload")
        iam = IAM("2. Least-privilege IAM:\nGlue + S3 for table-read")
        trust = IAM("3. Roles trust Clean Rooms\nfor this account only")
        rule = General("4. Aggregation rule:\nminimum distinct count")
        log = Cloudwatch("5. Query logs\n(365 days)")
        tls = S3("6. Private buckets,\nTLS only, versioned")
    pseudo >> iam >> trust >> rule >> log
    tls - Edge(style="dotted") - pseudo

with d("dr-resilience", "Resilience: everything is rebuildable except your source data"):
    with Cluster("Source of truth", graph_attr=TOOL):
        src = User("Data owner\nsystems")
    with Cluster("eu-west-1", graph_attr=IRE):
        data = S3("Dataset bucket\n(versioned, 30 days)")
        cr = room()
    code = Github("Terraform in Git")
    src >> data >> cr
    code >> Edge(label="re-apply") >> cr

with d("terraform-deployment", "Terraform deployment", direction="TB"):
    dev = User("Engineer")
    gh = Github("GitHub Actions")
    with Cluster("Landing Zone (consumed)", graph_attr=LZ):
        oidc = IAM("OIDC provider")
        state = S3("State bucket")
    with Cluster("eu-west-1", graph_attr=IRE):
        stack = General("Stack: lake, catalog,\naccess, collaboration")
    dev >> gh >> oidc >> stack
    stack >> state

with d("collaboration-model", "Collaboration model: two members, one room"):
    with Cluster("Retailer (creator)", graph_attr=IRE):
        rd = S3("retail_purchases")
        rm = General("Membership\n+ results role")
    with Cluster("Collaboration", graph_attr=TOOL):
        room_ = room()
        rule = General("Aggregation rules:\njoin required,\nmin count N")
    with Cluster("Media partner (invited)", graph_attr=PARTNER):
        pd = S3("media_exposures")
        pm = General("Membership")
    rd >> rm >> room_
    pd >> pm >> room_
    room_ >> rule >> Users("Aggregates")

with d("monitoring-and-audit", "Monitoring and audit"):
    with Cluster("eu-west-1", graph_attr=IRE):
        cr = room()
        logs = Cloudwatch("Query log group")
        ath = Athena("Athena workgroup")
        ev = Eventbridge("Failed-query rule")
        topic = SNS("Alert topic")
    cr >> logs
    ath >> ev >> topic
    topic >> User("On-call")