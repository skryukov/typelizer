# frozen_string_literal: true

RSpec.describe "Imports of custom types" do
  def imports_for(type)
    resource = Class.new do
      include ::Alba::Resource

      helper Typelizer::DSL

      typelize value: type
      attribute(:value) { nil }
    end
    stub_const("ImportsResource", resource)

    Typelizer::WriterContext.new.interface_for(resource).imports
  end

  it "skips the words of string literals" do
    expect(imports_for(["To Do", "In Progress"])).to be_empty
    expect(imports_for("Record<'In Progress', TextBlock | 'Won\\'t Fix'>")).to eq(["TextBlock"])
    expect(imports_for('Record<"Won\'t Fix", TextBlock>')).to eq(["TextBlock"])
  end

  it "finds types next to brackets, semicolons and ampersands" do
    expect(imports_for("(TextBlock | ImageBlock)[]")).to eq(%w[TextBlock ImageBlock])
    expect(imports_for("{text: TextBlock; image: ImageBlock}")).to eq(%w[TextBlock ImageBlock])
    expect(imports_for("TextBlock&ImageBlock")).to eq(%w[TextBlock ImageBlock])
  end
end
