# frozen_string_literal: true

RSpec.describe "Alba meta DSL hook" do
  let(:context) { Typelizer::WriterContext.new }
  let(:user) { Struct.new(:id).new(1) }

  it "preserves Alba's default :meta key when meta is called without a key argument" do
    plain_resource = Class.new do
      include ::Alba::Resource

      root_key :user
      attributes :id
      meta { {total: 1} }
    end

    typelized_resource = Class.new do
      include ::Alba::Resource
      include Typelizer::DSL

      root_key :user
      attributes :id
      typelize id: :number
      typelize_meta meta: "{total: number}"
      meta { {total: 1} }
    end
    stub_const("AlbaDefaultMetaResource", typelized_resource)

    expect(typelized_resource._meta.first).to eq(:meta)
    expect(typelized_resource.new(user).serialize).to eq(plain_resource.new(user).serialize)

    interface = context.interface_for(typelized_resource)
    expect(interface.meta_fields.map(&:name)).to eq([:meta])
    expect(interface.meta_fields.first.to_s).to eq("meta: {total: number}")
  end

  it "keeps explicit custom and nil meta keys working" do
    custom_resource = Class.new do
      include ::Alba::Resource
      include Typelizer::DSL

      root_key :user
      attributes :id
      typelize_meta metadata: "{total: number}"
      meta(:metadata) { {total: 1} }
    end
    stub_const("AlbaCustomMetaResource", custom_resource)

    nil_resource = Class.new do
      include ::Alba::Resource
      include Typelizer::DSL

      root_key :user
      attributes :id
      meta(nil) { {total: 1} }
    end
    stub_const("AlbaNilMetaResource", nil_resource)

    expect(custom_resource._meta.first).to eq(:metadata)
    expect(JSON.parse(custom_resource.new(user).serialize)).to eq({"user" => {"id" => 1}, "metadata" => {"total" => 1}})
    expect(context.interface_for(custom_resource).meta_fields.map(&:name)).to eq([:metadata])

    expect(nil_resource._meta.first).to be_nil
    expect(JSON.parse(nil_resource.new(user).serialize)).to eq({"user" => {"id" => 1}, "total" => 1})
    expect(context.interface_for(nil_resource).meta_fields).to be_empty
  end
end
