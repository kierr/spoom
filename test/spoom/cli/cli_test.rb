# typed: true
# frozen_string_literal: true

require "test_with_project"

module Spoom
  module Cli
    class CliTest < TestWithProject
      def setup
        @project.bundle_install!
      end

      def test_display_current_version_short_option
        result = @project.spoom("-v")
        assert_equal("Spoom v#{Spoom::VERSION}", result.out.strip)
      end

      def test_display_current_version_long_option
        result = @project.spoom("--version")
        assert_equal("Spoom v#{Spoom::VERSION}", result.out.strip)
      end

      def test_display_help_long_option
        result = @project.spoom("--help")
        assert_equal(<<~OUT, result.out)
          Commands:
            spoom --version       # Show version
            spoom help [COMMAND]  # Describe available commands or one specific command

            spoom assertions  # Translate type assertions from/to RBI and RBS
              spoom assertions translate  # Translate type assertions from/to RBI and RBS

            spoom bump  # Change Sorbet sigils from one strictness to another when no errors
              spoom bump bump DIRECTORY  # Change Sorbet sigils from one strictness to ...

            spoom coverage  # Collect metrics related to Sorbet coverage
              spoom coverage snapshot  # Run srb tc and display metrics
              spoom coverage timeline  # Replay a project and collect metrics
              spoom coverage report    # Produce a typing coverage report
              spoom coverage open      # Open the typing coverage report

            spoom deadcode  # Analyze code to find deadcode
              spoom deadcode deadcode PATH...  # Analyze PATHS to find dead code
              spoom deadcode remove LOCATION   # Remove dead code at LOCATION

            spoom lsp  # Send LSP requests to Sorbet
              spoom lsp list     # List all known symbols
              spoom lsp hover    # Request hover information
              spoom lsp defs     # List definitions of a symbol
              spoom lsp find     # Find symbols matching a query
              spoom lsp symbols  # List symbols from a file
              spoom lsp refs     # List references to a symbol
              spoom lsp sigs     # List signatures for a symbol
              spoom lsp types    # Display type of a symbol

            spoom metrics  # Collect metrics about Sorbet usage
              spoom metrics show  # Show metrics about Sorbet usage

            spoom sigs  # Translate signatures from/to RBI and RBS
              spoom sigs translate  # Translate signatures from/to RBI and RBS
              spoom sigs strip      # Strip all the signatures from the files
              spoom sigs export     # Export gem files signatures

            spoom tc  # Run typechecking with advanced options
              spoom tc tc  # Run `srb tc`

          Options:
                [--color], [--no-color], [--skip-color]  # Use colors
                                                         # Default: true
            -p, [--path=PATH]                            # Run spoom in a specific path
                                                         # Default: .

        OUT
      end
    end
  end
end
