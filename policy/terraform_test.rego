package main

import rego.v1

test_open_firewall_denied if {
	count(deny) > 0 with input as {"resource_changes": [{
		"address": "google_compute_firewall.x",
		"type": "google_compute_firewall",
		"change": {"actions": ["create"], "after": {"source_ranges": ["0.0.0.0/0"]}},
	}]}
}

test_lb_range_allowed if {
	count(deny) == 0 with input as {"resource_changes": [{
		"address": "google_compute_firewall.x",
		"type": "google_compute_firewall",
		"change": {"actions": ["create"], "after": {"source_ranges": ["35.191.0.0/16"]}},
	}]}
}

test_unlabeled_bucket_denied if {
	count(deny) > 0 with input as {"resource_changes": [{
		"address": "google_storage_bucket.x",
		"type": "google_storage_bucket",
		"change": {"actions": ["create"], "after": {"effective_labels": {"ambiente": "test"}}},
	}]}
}
