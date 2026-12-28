# Hoare’s FIND

The procedure partitions a one-based array around the requested rank. The
open termination check for `find` concerns progress of the active interval.
Re-establishing the partition says where values lie. It still leaves the
proof that a further iteration narrows the interval.
