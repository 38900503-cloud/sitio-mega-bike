class AddCancelledAtToAppointments < ActiveRecord::Migration[7.1]
  def change
    # El turno cancelado no se borra: queda en el historial con la fecha y quién lo canceló.
    add_column :appointments, :cancelled_at, :datetime
    add_column :appointments, :cancelled_by, :string
    add_index :appointments, :cancelled_at
  end
end
