enum HostProblem { empty, invalid }

/// The original's rule: an IP address or a name, no port, slash or spaces.
HostProblem? checkHost(String host) {
  if (host.isEmpty) return HostProblem.empty;
  return host.contains(RegExp(r'[/:\s]')) ? HostProblem.invalid : null;
}
