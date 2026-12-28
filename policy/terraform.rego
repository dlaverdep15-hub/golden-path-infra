package main

import rego.v1

required_labels := {"proyecto", "ambiente", "centro_costo", "administrado_por"}

labeled_types := {"google_storage_bucket", "google_compute_instance_template", "google_compute_global_address", "google_compute_global_forwarding_rule"}

changing contains rc if {
	some rc in input.resource_changes
	rc.change.after != null
}

deny contains msg if {
	some rc in changing
	rc.type in labeled_types
	labels := object.get(rc.change.after, "effective_labels", {})
	missing := required_labels - {k | some k, _ in labels}
	count(missing) > 0
	msg := sprintf("%s: faltan etiquetas %v", [rc.address, missing])
}

deny contains msg if {
	some rc in changing
	rc.type == "google_compute_firewall"
	count(object.get(rc.change.after, "deny", [])) == 0
	some range in rc.change.after.source_ranges
	range == "0.0.0.0/0"
	msg := sprintf("%s: ingreso abierto a internet", [rc.address])
}

deny contains msg if {
	some rc in changing
	rc.type == "google_compute_instance_template"
	some nic in rc.change.after.network_interface
	count(object.get(nic, "access_config", [])) > 0
	msg := sprintf("%s: la VM no puede tener IP pública", [rc.address])
}

deny contains msg if {
	some rc in changing
	rc.type == "google_storage_bucket_iam_member"
	rc.change.after.member in {"allUsers", "allAuthenticatedUsers"}
	msg := sprintf("%s: acceso público al bucket", [rc.address])
}

deny contains msg if {
	some rc in input.resource_changes
	rc.type == "google_storage_bucket"
	"delete" in rc.change.actions
	msg := sprintf("%s: el plan elimina un bucket", [rc.address])
}
