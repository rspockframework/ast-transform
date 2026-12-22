# frozen_string_literal: true

module ASTTransform
  module InstructionSequence
    # The directory under tmp/ast_transform/ holding the rewritten copies of
    # files outside the project, at their absolute paths.
    EXTERNAL_DIRECTORY = "_external"

    class << self
      def using_bootsnap_compilation?
        filepath, = RubyVM::InstructionSequence.method(:load_iseq).source_location
        filepath =~ %r{/bootsnap/}
      rescue NameError
        false
      end

      def source_to_transformed_iseq(source, source_path)
        transformer = ASTTransform::Transformer.new(ASTTransform::Transformation.new)
        rewritten_file_pathname = write_pathname(source_path)

        rewritten_source = transformer.transform_file_source(source, source_path, rewritten_file_pathname.to_s)
        write(rewritten_source, rewritten_file_pathname)

        RubyVM::InstructionSequence.compile(rewritten_source, source_path, source_path)
      end

      # Where the rewritten source of +file_path+ is kept for a reader (a
      # debugger, a backtrace): under the project's tmp/ast_transform/, at the
      # file's path relative to the project. A file outside the project has no
      # such path without `..` segments, which would walk the copy back out of
      # tmp/; it is kept under tmp/ast_transform/_external/ at its absolute
      # path instead.
      def write_pathname(file_path)
        project_pathname = Pathname.new(File.expand_path(""))
        output_pathname = project_pathname.join("tmp", "ast_transform")
        relative_source_file_pathname = Pathname.new(File.expand_path(file_path)).relative_path_from(project_pathname)
        return output_pathname.join(relative_source_file_pathname) unless relative_source_file_pathname.each_filename.first == ".."

        output_pathname.join(EXTERNAL_DIRECTORY, Pathname.new(File.expand_path(file_path)).relative_path_from(Pathname.new("/")))
      end

      def write(string, pathname)
        FileUtils.mkdir_p(pathname.dirname)
        File.open(pathname, "w") do |file|
          file.write(string)
        end
      end
    end
  end
end
