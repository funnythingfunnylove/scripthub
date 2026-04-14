#!/bin/bash
# Tools: bash, curl, perl
# cloudflare-blog.sh - Extract posts from Cloudflare Blog and output in Markdown format

RSS_URL="https://blog.cloudflare.com/rss"

# Fetch RSS and parse using perl for robust multiline handling
curl -s "$RSS_URL" | perl -ne '
    BEGIN { undef $/; }
    while (/<item>(.*?)<\/item>/gs) {
        my $item = $1;
        my ($title) = $item =~ /<title><!\[CDATA\[(.*?)\]\]><\/title>/s;
        my ($link) = $item =~ /<link>(.*?)<\/link>/s;
        my ($desc) = $item =~ /<description><!\[CDATA\[(.*?)\]\]><\/description>/s;
        
        # Fallbacks for non-CDATA tags
        if (!$title) { ($title) = $item =~ /<title>(.*?)<\/title>/s; }
        if (!$desc) { ($desc) = $item =~ /<description>(.*?)<\/description>/s; }
        
        if ($title && $link) {
            # Strip HTML tags from description
            $desc =~ s/<.*?>//gs;
            # Decode common HTML entities (minimal set)
            $desc =~ s/&nbsp;/ /g;
            $desc =~ s/&amp;/&/g;
            $desc =~ s/&lt;/</g;
            $desc =~ s/&gt;/>/g;
            $desc =~ s/&quot;/"/g;
            
            # Clean up whitespace
            $desc =~ s/^\s+|\s+$//gs;
            $desc =~ s/\n/ /gs;
            $desc =~ s/\s+/ /gs;
            
            # Output in requested format: [title](url) + summary
            print "[$title]($link) + $desc\n\n";
        }
    }
'
