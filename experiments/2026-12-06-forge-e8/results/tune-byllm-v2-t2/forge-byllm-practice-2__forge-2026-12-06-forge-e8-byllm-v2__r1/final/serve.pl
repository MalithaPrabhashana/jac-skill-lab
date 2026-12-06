#!/usr/bin/perl
use warnings;
use strict;
use Socket;
use FileHandle;

my $port = 8000;
my $addr = 'localhost';

socket(my $server, PF_INET, SOCK_STREAM, getprotobyname('tcp')) or die "socket: $!";
setsockopt($server, SOL_SOCKET, SO_REUSEADDR, 1) or die "setsockopt: $!";
bind($server, sockaddr_in($port, inet_aton($addr))) or die "bind: $!";
listen($server, 1) or die "listen: $!";

print "Server listening on http://$addr:$port/\n";

while (accept(my $client, $server)) {
    my $request = '';
    while (<$client>) {
        $request .= $_;
        last if /^\r?$/;
    }

    if ($request =~ /^GET\s+\//) {
        open(my $fh, '<', 'client.html') or die "Cannot open client.html: $!";
        my $content = do { local $/; <$fh> };
        close($fh);

        my $length = length($content);
        print $client "HTTP/1.1 200 OK\r\n";
        print $client "Content-Type: text/html\r\n";
        print $client "Content-Length: $length\r\n";
        print $client "Connection: close\r\n";
        print $client "\r\n";
        print $client $content;
    } else {
        print $client "HTTP/1.1 404 Not Found\r\n";
        print $client "Content-Length: 0\r\n";
        print $client "\r\n";
    }
    close($client);
}
close($server);
