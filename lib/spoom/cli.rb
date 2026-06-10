# typed: true
# frozen_string_literal: true

require "thor"

require_relative "cli/helper"
require_relative "cli/deadcode"
require_relative "cli/srb"

module Spoom
  module Cli
    class Main < Thor
      include Helper

      class_option :color, type: :boolean, default: true, desc: "Use colors"
      class_option :path, type: :string, default: ".", aliases: :p, desc: "Run spoom in a specific path"

      map T.unsafe(["--version", "-v"] => :__print_version)

      # Canonical top-level commands

      desc "assertions", "Translate type assertions from/to RBI and RBS"
      subcommand "assertions", Spoom::Cli::Srb::Assertions

      desc "bump", "Change Sorbet sigils from one strictness to another when no errors"
      subcommand "bump", Spoom::Cli::Srb::Bump

      desc "coverage", "Collect metrics related to Sorbet coverage"
      subcommand "coverage", Spoom::Cli::Srb::Coverage

      desc "deadcode", "Analyze code to find deadcode"
      subcommand "deadcode", Spoom::Cli::Deadcode

      desc "lsp", "Send LSP requests to Sorbet"
      subcommand "lsp", Spoom::Cli::Srb::LSP

      desc "metrics", "Collect metrics about Sorbet usage"
      subcommand "metrics", Spoom::Cli::Srb::Metrics

      desc "sigs", "Translate signatures from/to RBI and RBS"
      subcommand "sigs", Spoom::Cli::Srb::Sigs

      desc "tc", "Run typechecking with advanced options"
      subcommand "tc", Spoom::Cli::Srb::Tc

      # Deprecated: `spoom srb` namespace kept for backward compatibility.
      # All commands are now available directly at the top level (e.g. `spoom bump`).
      desc "srb", "Sorbet related commands (deprecated: use top-level commands instead)", hide: true
      subcommand "srb", Spoom::Cli::Srb::Main

      # Add deprecation warning when the `srb` namespace is invoked.
      # Thor's subcommand replaces the method, so we invoke the subcommand class directly.
      def srb(*args)
        say_warning("The `spoom srb` namespace is deprecated. Use `spoom <command>` directly (e.g. `spoom bump`).")
        invoke(Cli::Srb::Main, args, options)
      end

      desc "--version", "Show version"
      def __print_version
        puts "Spoom v#{Spoom::VERSION}"
      end

      class << self
        def exit_on_failure?
          true
        end

        # Override Thor's default help to expand subcommand contents inline,
        # so users see the full command tree without re-running help per subcommand.
        def help(shell, subcommand = false)
          # Non-subcommand commands (e.g. --version)
          list = printable_commands(true, subcommand).reject do |item|
            subcommands.any? { |sc| item.first.start_with?("spoom #{sc}") }
          end
          sort_commands!(list)

          shell.say "Commands:"
          shell.print_table(list, indent: 2, truncate: true)

          # Expand each subcommand's commands inline
          subcommand_classes.each do |name, klass|
            next if commands[name]&.hidden?
            sub_list = klass.printable_commands(false).reject do |item|
              item.first.end_with?("tree") || item.first.end_with?("help [COMMAND]")
            end
            next if sub_list.empty?

            shell.say
            shell.say "  #{banner_for_subcommand(name)}  # #{subcommand_description(name)}"
            shell.print_table(sub_list, indent: 4, truncate: true)
          end

          shell.say
          class_options_help(shell)
        end

        #: (String name) -> String
        def banner_for_subcommand(name)
          "spoom #{name}"
        end

        #: (String name) -> String
        def subcommand_description(name)
          cmd = commands[name]
          cmd&.description&.gsub(/\s+/m, ' ') || ""
        end
      end
    end
  end
end
