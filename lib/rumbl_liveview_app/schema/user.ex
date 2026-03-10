defmodule RumblLiveviewApp.Schema.User do
  use Ecto.Schema
  import Ecto.Changeset

  schema "users" do
    field :name, :string
    field :email, :string
    field :password, :string, virtual: true
    field :password_hash, :string
    timestamps()
  end

  def sign_up_changeset(user, attrs) do
    user
    |> cast(attrs, [:name, :email, :password])
    |> validate_required([:name, :email, :password])
    |> validate_length(:password, min: 8)
    |> unique_constraint(:email)
    |> hash_password()
  end

  defp hash_password(changeset) do
    if password = get_change(changeset, :password) do
      put_change(
        changeset,
        :password_hash,
        Bcrypt.hash_pwd_salt(password)
      )
    else
      changeset
    end
  end

  def update_changeset(user, attrs) do
    user
    |> cast(attrs, [:name, :email])
    |> validate_required([:name, :email],
      message: "This field cannot be empty"
    )
    |> validate_format(:email, ~r/^[^\s]+@[^\s]+\.[^\s]+$/,
      message: "Must be a valid email")
  end

  def login_changeset(user, attrs) do
    user
    |> cast(attrs, [:email, :password])
    |> validate_required([:email, :password],
        message: "This field cannot be empty"
      )
    |> validate_format(:email,
        ~r/^[^\s]+@[^\s]+\.[^\s]+$/,
        message: "Invalid email format"
      )
  end
end
