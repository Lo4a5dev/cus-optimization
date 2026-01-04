$(function() {
  
    const resourceName = GetParentResourceName();

    window.addEventListener('message', function(event) {
        if (event.data.action === "open") {
            $('body').fadeIn(200);
        } else if (event.data.action === "updateStats") {
            $('#fps').text(event.data.fps);
            $('#ping').text(event.data.ping);
        }
    });

    $('.opt-btn').click(function() {
        $('.opt-btn').removeClass('active');
        $(this).addClass('active');
        $.post(`https://${resourceName}/previewSettings`, JSON.stringify({ 
            level: $(this).data('level') 
        }));
    });

window.addEventListener('message', function(event) {
    if (event.data.action === "open") {
    
        $('body').stop(true, true).fadeIn(300).css("display", "block");
    } else if (event.data.action === "close") {
        $('body').stop(true, true).fadeOut(300);
    }
   
});

});

function updateDesc(type) {
    const desc = document.getElementById('profile-desc');
    const texts = {
        std: "<b>STANDARD:</b> Default visuals. High fidelity.",
        bal: "<b>BALANCED:</b> 50% Shadow reduction. Optimized for stability.",
        ult: "<b>ULTRA FPS:</b> No dynamic shadows. Aggressive distance culling."
    };
    if (desc) { desc.innerHTML = texts[type]; }
}

function apply(level, type) {
    updateDesc(type);
    $.post(`https://${GetParentResourceName()}/previewSettings`, JSON.stringify({level: level}));
}

window.addEventListener('message', function(event) {
    let item = event.data;

    if (item.action === "open") {
        $('body').fadeIn(300);
     
        $('#results-banner').hide(); 
    } 
    else if (item.action === "close") {
        $('body').fadeOut(300);
    } 
    else if (item.action === "showResults") {
    
        const fpsVal = document.getElementById('max-fps-val');
        if (fpsVal) { fpsVal.innerText = item.maxFps; }
        
       
        $('body').show(); 
        $('#results-banner')
            .stop(true, true)
            .fadeIn(600)
            .delay(4000)
            .fadeOut(600, function() {
            
                $('body').hide(); 
            });
    }
});