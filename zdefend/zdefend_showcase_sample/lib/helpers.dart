Map<String, dynamic> buildForensics(int threatId) { 
  Map<String, dynamic> forensics = {};

  switch (threatId) { 
    case 13:
      forensics['Application'] = 'com.montimage.eicar_virus';
      forensics['Process'] = 'Testing Malware (EICAR virus)';
      break;

    case 24:
      forensics['server_untrusted_profile_detail'] = {'profile_name':'simulated_untrusted_profile'};
      break;
        
    case 45: // suspicious profile
      forensics['server_suspicious_profile_detail'] = {'profile_name':'simulated_suspicious_profile'};
      break;
    
    case 42: // SUSPICIOUS_APP
      forensics['server_suspicious_ipa_detail'] = {'app_name':'Net Analyzer','filename':'Net Analyzer','is_blacklisted':true,'is_malicious':false,'package':'com.example.net_analyzer'};
      break;
    
    case 93: // OUT_OF_COMPLIANCE_APP
      forensics['server_ooc_detail']={'app_name':'simulated_ooc_app_name','package':'com.example.simulated_ooc_app_name'};
      break;
  }

  return forensics;
}
