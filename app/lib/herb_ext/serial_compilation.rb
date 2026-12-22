module HerbExt
  module SerialCompilation
    COMPILER = Monitor.new

    def call(...) = COMPILER.synchronize { super }

    def compile_for_dependencies(...) = COMPILER.synchronize { super }

    def compile_for_schema(...) = COMPILER.synchronize { super }

    def compile_for_block(...) = COMPILER.synchronize { super }
  end
end
