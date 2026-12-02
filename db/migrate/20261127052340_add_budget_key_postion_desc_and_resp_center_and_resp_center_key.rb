class AddBudgetKeyPostionDescAndRespCenterAndRespCenterKey < ActiveRecord::Migration[8.1]
  def change
    add_column :movements, :budget_key, :string
    add_column :movements, :position_desc, :string
    add_column :movements, :position_code, :string
    add_column :movements, :resp_center_key, :string
    add_column :movements, :adscription, :string
  end
end
