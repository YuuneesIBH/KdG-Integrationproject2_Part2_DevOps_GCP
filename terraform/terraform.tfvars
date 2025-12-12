project_id = "jouw-gcp-project-id"

region = "europe-west1"

cluster_name = "kdg-ip3-cluster"
environment  = "dev"

machine_type    = "e2-medium"
node_count      = 2
min_node_count  = 1
max_node_count  = 3
use_preemptible = true

gcp_credentials_file = "../gcp-key.json"