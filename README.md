# My NixOS config

## The repo
This repository is a repo containing all of my nixOS configurations.

## The flake
Use the following command to initiate the configuration using a nix flake
```
sudo nixos-rebuild switch --flake .#host
```

Where \#host is any of the following devices: 
- legend

### Building without activating
To test that the configuration evaluates and builds without changing the running system, use
```
nixos-rebuild build --flake .#host
```
This does not require sudo and does not activate the configuration. Use this to verify changes (e.g. a new module) before running `switch`.

## The NH tool

Using nh you can simplify a lot of the commands you need to run for nix flakes.

### Updating the flake
To update the flake using nh, you can use
```
nh os switch . -H hostname -a -u
```

### Rebuilding
To rebuild the system using nh, you can use
```
nh os switch . -H hostname -a
```

### Garbage collection
To run garbage collection using nh, you can use
```
nh clean all
```
Or 
```
sudo nix-collect-garbage -d
```

### Checking the flake for syntax errors
To check the flake for syntax errors, you can use

```
nix flake check
```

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
