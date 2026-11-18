"""Barrel module re-exporting the order service API."""

import from orders.service { open_order, add_to_order, mark_ready, pay, order_total, order_status }
