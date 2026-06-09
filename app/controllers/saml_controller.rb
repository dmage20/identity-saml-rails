class SamlController < ApplicationController
  skip_before_action :verify_authenticity_token, only: [:consume, :logout, :slo_logout]
  
  before_action :set_auth_context, only: [:index, :login_get, :login_post]
  before_action :set_client, only: [:login_get, :login_post, :logout, :slo_logout, :consume]

  def index
    login_path = login_get_path(ial: @auth_context.ial, aal: @auth_context.aal)

    render :index, locals: {
      auth_context: @auth_context,
      login_path:,
      method: 'get'
    }
  end

  def login_get
    Rails.logger.info 'Logging in via GET'
    request_url = @client.build_login_get_url(skip_encryption: @auth_context.skip_encryption)
    
    redirect_to request_url, allow_other_host: true
  end

  def login_post
    Rails.logger.info 'Logging in via POST'
    data = @client.build_login_post_data(relay_state: params[:id], skip_encryption: @auth_context.skip_encryption)
    
    render :login_post, locals: { login_url: data[:login_url], post_params: data[:post_params] }
  end

  def logout
    Rails.logger.info 'Logout received'
    redirect_to @client.build_logout_url(current_user.uuid), allow_other_host: true
  end

  def slo_logout
    Rails.logger.info 'Logout response received'
    logout_response = @client.parse_logout_response(params[:SAMLResponse])

    if logout_response.validate # ruby-saml uses is_valid? for some and validate for others inconsistently
      Rails.logger.info 'Logout OK'
      CurrentUser.logout!(session)
      flash[:success] = 'You have been logged out.'
    else
      Rails.logger.info 'Logout failed'
      flash[:error] = 'Logout failed!'
    end

    redirect_to root_path
  end


  def consume
    response = @client.parse_auth_response(params.fetch('SAMLResponse'))

    if response.is_valid? # ruby-saml uses is_valid? for some and validate for others inconsistently
      user_uuid = response.name_id.gsub(/^_/, '')
      Rails.logger.info "Got SAMLResponse from NAMEID: #{user_uuid}"

      if session.delete(:step_up_enabled)
        aal = session.delete(:step_up_aal)
        redirect_to login_get_path(aal: aal, ial: '2')
      else
        CurrentUser.login!(session, response)

        Rails.logger.info 'SAML Success!'
        flash[:success] = 'Login was a Success!'
        redirect_to root_path
      end
    else
      Rails.logger.info 'SAML Fail'
      @errors = response.errors
      render :failure
    end
  end

  def failure_to_proof
    Rails.logger.info 'Failure to Proof'
  end

  private

  def set_auth_context
    @auth_context = AuthContext.new(params: params, session: session, requested_attributes_opts: helpers.requested_attributes_options)
  end

  def set_client
    if @auth_context
      @client = SamlClient.new(
        ial: @auth_context.ial, 
        aal: @auth_context.aal, 
        force_authn: @auth_context.force_authn, 
        requested_attributes: @auth_context.requested_attributes
      )
    else
      @client = SamlClient.new
    end
  end
end
