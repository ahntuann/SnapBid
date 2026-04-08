class Admin::QuickAdminAccountsController < Admin::BaseController
  def new
    @default_password = suggested_password
  end

  def create
    email = quick_admin_params[:email].to_s.strip.downcase
    name = quick_admin_params[:name].to_s.strip
    raw_password = quick_admin_params[:password].to_s
    password = raw_password.present? ? raw_password : suggested_password

    if User.exists?(email: email)
      @default_password = suggested_password
      flash.now[:alert] = "Email đã tồn tại. Vui lòng dùng email khác."
      return render :new, status: :unprocessable_entity
    end

    @created_admin = User.new(
      email: email,
      name: name,
      role: :admin,
      password: password,
      password_confirmation: password,
      email_verified_at: Time.current
    )

    if @created_admin.save
      @generated_password = password
      flash.now[:notice] = "Đã tạo nhanh tài khoản quản trị viên thành công."
      return render :new, status: :created
    end

    @default_password = suggested_password
    flash.now[:alert] = @created_admin.errors.full_messages.to_sentence.presence || "Tạo tài khoản thất bại."
    render :new, status: :unprocessable_entity
  end

  private

  def quick_admin_params
    params.permit(:name, :email, :password)
  end

  def suggested_password
    "Admin@#{SecureRandom.hex(4)}"
  end
end
