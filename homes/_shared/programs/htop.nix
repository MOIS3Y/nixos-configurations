# █░█ ▀█▀ █▀█ █▀█ ▀
# █▀█ ░█░ █▄█ █▀▀ ▄
# -- -- -- -- -- --
# Configures the htop interactive process viewer.

{ config, ... }:
{
  programs.htop = {
    enable = true;
    settings =
      with config.lib.htop;
      {
        fields = with config.lib.htop.fields; [
          USER
          PID
          PPID
          STATE
          PRIORITY
          NICE
          PERCENT_CPU
          PERCENT_MEM
          TIME
          COMM
        ];
        header_margin = false;
        hide_threads = true;
        hide_kernel_threads = true;
        hide_userland_threads = true;
        highlight_base_name = true;
        highlight_megabytes = true;
        shadow_other_users = true;
        show_cpu_frequency = true;
        show_program_path = false;
        sort_key = config.lib.htop.fields.PERCENT_MEM;
      }
      // leftMeters [
        (bar "LeftCPUs")
        (bar "Memory")
        (bar "Swap")
      ]
      // rightMeters [
        (bar "RightCPUs")
        (bar "Battery")
        (text "Tasks")
        (text "LoadAverage")
        (text "Uptime")
      ];
  };
}
