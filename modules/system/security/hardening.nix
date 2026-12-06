{
  den.aspects.security.hardening.nixos = {
    boot = {
      kernel.sysctl = {
        # hide kernel logs from unprivileged users
        "kernel.dmesg_restrict" = 1;
        # hide kernel pointers from unprivileged users
        "kernel.kptr_restrict" = 2;
        # nothing we run needs unprivileged BPF
        "kernel.unprivileged_bpf_disabled" = 1;
        # harden BPF JIT for all users
        "net.core.bpf_jit_harden" = 2;
      };
      kernelParams = [
        "slab_nomerge" # don't merge similar slab caches
        "page_alloc.shuffle=1" # randomise the page allocator free lists
      ];
    };

    # don't keep core dumps as they can contain secrets
    systemd.coredump.settings.Coredump.Storage = "none";
  };
}
