*** Settings ***
Library    QForce
Library    String

Suite Setup       Setup Browser
Suite Teardown    Close All Browsers


*** Variables ***
${BROWSER}      ${browser}
${LOGIN_URL}    ${login_url}
${USERNAME}     ${username}
${PASSWORD}     ${password}
${SECRET}       ${secret}
    


*** Keywords ***

Setup Browser
    Open Browser    about:blank    ${BROWSER}
    SetConfig       LineBreak      ${EMPTY}
    SetConfig       DefaultTimeout    20s


Login To Salesforce
    GoTo        ${LOGIN_URL}

    TypeText    Username    ${USERNAME}    delay=1
    TypeText    Password    ${PASSWORD}
    ClickText   Log In

    ${MFA_needed}=    Run Keyword And Return Status
    ...    VerifyText    Verify Your Identity

    Run Keyword If    ${MFA_needed}    Fill MFA


Fill MFA
    ${otp}=    Generate OTP    ${SECRET}
    TypeText    Verification Code    ${otp}
    ClickText   Verify

Generate OTP
    [Arguments]    ${secret}
    ${otp}=    Evaluate    pyotp.TOTP("${secret}").now()    modules=pyotp
    RETURN    ${otp}


*** Test Cases ***
Salesforce Login Automation
    Login To Salesforce

    LaunchApp    Sales
    ClickText    Accounts
    ClickText    New    partial_match=False
    UseModal    On
    ClickText    Next
    TypeText    *Account Name    Test Account
    PickList    *Industry    Banking
    TypeText    *Phone    9876543210
    PickList    *Ownership    Public
    TypeText    *Website    www.test.com
    TypeText    *Annual Revenue    1000
    ClickText    Save    partial_match=False
    TypeText    Account Site    100
    ClickText    Save    partial_match=False
    UseModal    Off

