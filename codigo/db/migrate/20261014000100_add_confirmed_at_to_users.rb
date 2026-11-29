class AddConfirmedAtToUsers < ActiveRecord::Migration[7.1]
  def up
    add_column :users, :confirmed_at, :datetime
    # Las cuentas que ya existían antes de esta validación quedan confirmadas
    # de entrada (no tiene sentido pedirles que confirmen algo retroactivo).
    execute "UPDATE users SET confirmed_at = created_at WHERE confirmed_at IS NULL"
  end

  def down
    remove_column :users, :confirmed_at
  end
end
