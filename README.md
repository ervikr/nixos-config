# My NixOS config
### Connect to AnyConnect VPN (Azure AD / SAML SSO) via nixos-anyconnect-webauth
```
vpn-connect <name>
```
Example
```
vpn-connect ntnu        # gateway: vpn.ntnu.no
vpn-disconnect ntnu
```
On connect, a browser window opens for the Azure AD / SAML MFA flow; the tunnel comes up automatically afterwards.

#### Why nixos-anyconnect-webauth over openconnect-sso?
`openconnect-sso` forks are broken on current nixpkgs, and plain `openconnect` fails with "No SSO handler" on Azure AD endpoints. This module uses `networkmanager-openconnect` with `nm-applet` as the secrets agent instead.
