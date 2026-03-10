defmodule RumblLiveviewApp.Context.Users do
  alias RumblLiveviewApp.Repo
  alias RumblLiveviewApp.Schema.User

  def register_user(attrs) do
    %User{}
    |> User.sign_up_changeset(attrs)
    |> Repo.insert()
  end

  def authenticate_user(email, password) do
    user = Repo.get_by(User, email: email)

    if user && Bcrypt.verify_pass(password, user.password_hash) do
      {:ok, user}
    else
      :error
    end
  end

  def get_user_by_email(email) do
    case Repo.get_by(User, email: email) do
      nil ->
        :error

      user ->
        {:ok, user}
    end
  end

  def update_password(user, new_password) do
    hashed = Bcrypt.hash_pwd_salt(new_password)

    user
    |> Ecto.Changeset.change(password_hash: hashed)
    |> Repo.update()
  end

  def get_user(id) do
    Repo.get(User, id)
  end

  def update_user(%User{} = user, attrs) do
    user
    |> User.update_changeset(attrs)
    |> Repo.update()
  end
end
