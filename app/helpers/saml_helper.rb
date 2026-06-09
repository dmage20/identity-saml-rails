module SamlHelper
  def ial_select_options
    [
      [ "sp", "Service Provider setting" ],
      [ "1", "Authentication only (default)" ],
      [ "2", "Identity-verified" ],
      [ "0", "IALMax" ],
      [ "facial-match-preferred", "Facial Match Preferred (ACR)" ],
      [ "facial-match-required", "Facial Match Required (ACR)" ],
      [ "step-up", "Step-up Flow" ]
    ]
  end

  def aal_select_options
    [
      [ "sp", "ServiceProvider configured" ],
      [ "", "Default" ],
      [ "2", "AAL2" ],
      [ "2-phishing_resistant", "Phishing-resistant AAL2" ],
      [ "2-hspd12", "HSPD12 required" ]
    ]
  end

  def skip_encryption_options
    [
      [ nil, "With Encryption" ],
      [ "true", "Skip encryption" ]
    ]
  end

  def force_authn_options
    [
      [ nil, "false" ],
      [ "true", "true" ]
    ]
  end

  def login_method_options
    [
      [ "get", "GET" ],
      [ "post", "POST" ]
    ]
  end

  def requested_attributes_options
    %w[
      uuid
      email
      all_emails
      ial
      aal
      first_name
      last_name
      address1
      address2
      city
      state
      zipcode
      phone
      dob
      ssn
      verified_at
      x509_issuer
      x509_subject
      x509_presented
    ]
  end

  def default_requested_attributes_by_ial
    ial2_options = [
      "2",
      "facial-match-preferred",
      "facial-match-required",
      "enhanced-ipp-required"
    ]

    default_attributes = {
      nil => %w[email x509_presented],
      "0" => %w[email ssn x509_presented],
      "1" => %w[email x509_presented]
    }

    ial2_options.each do |ial2_option|
      default_attributes[ial2_option] = %w[
        email
        ssn
        phone
        address1
        address2
        city
        state
        zipcode
        x509_presented
      ]
    end

    default_attributes
  end
end
